create table public.madrid_hourly_rain (
  hour_start timestamptz primary key,
  rain_mm numeric not null check (rain_mm between 0 and 1000),
  check (hour_start = date_trunc('hour', hour_start, 'UTC'))
);

create index madrid_hourly_rain_wet_hours_idx
  on public.madrid_hourly_rain (hour_start) where rain_mm >= 0.1;

create table public.madrid_rain_refresh (
  singleton boolean primary key default true check (singleton),
  next_attempt_at timestamptz not null default '-infinity',
  lease_token uuid,
  first_hour timestamptz,
  last_hour timestamptz
);

alter table public.madrid_hourly_rain enable row level security;
alter table public.madrid_rain_refresh enable row level security;
revoke all on public.madrid_hourly_rain, public.madrid_rain_refresh
  from public, anon, authenticated;
insert into public.madrid_rain_refresh default values;

create function public.madrid_journey_had_rain(
  p_started_at timestamptz, p_ended_at timestamptz
)
returns boolean
language sql stable
set search_path = ''
as $$
  select exists (
    select 1 from public.madrid_hourly_rain rain
    where rain.rain_mm >= 0.1
      and rain.hour_start >= date_trunc('hour', p_started_at, 'UTC') - interval '1 hour'
      and rain.hour_start < p_ended_at
  );
$$;

create function public.profile_rainy_journeys(p_user_id uuid)
returns table (started_at timestamptz, ended_at timestamptz)
language sql stable
set search_path = ''
as $$
  with years as (
    select distinct extract(year from trip.started_at at time zone 'Europe/Madrid')::integer as year
    from public.trips trip
    where trip.user_id = p_user_id and trip.provider = 'bicimad'
      and trip.duration_seconds > 0 and trip.origin_station_id <> trip.destination_station_id
  )
  select journey.started_at, journey.started_at + journey.duration_seconds * interval '1 second'
  from years
  cross join lateral public.wrapped_year_journeys(array[p_user_id], years.year) journey
  where public.madrid_journey_had_rain(
    journey.started_at, journey.started_at + journey.duration_seconds * interval '1 second'
  );
$$;

create function public.get_own_rainy_journeys()
returns jsonb
language sql stable security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(to_jsonb(journey)), '[]'::jsonb)
  from public.profile_rainy_journeys(auth.uid()) journey;
$$;

create function public.refresh_profile_rain_achievement(p_user_id uuid)
returns void
language plpgsql security definer
set search_path = ''
as $$
begin
  -- Trip sync and weather refresh can recalculate the same profile concurrently.
  perform pg_advisory_xact_lock(hashtextextended(p_user_id::text, 0));

  with rainy_journeys as materialized (
    select journey.ended_at, row_number() over (order by journey.started_at, journey.ended_at) as position
    from public.profile_rainy_journeys(p_user_id) journey
  ), progress as (
    select count(*)::integer as total from rainy_journeys
  ), levels(level_id, threshold) as (
    values ('graphite', 1), ('bronze', 5), ('silver', 20), ('gold', 50)
  ), removed as (
    delete from public.user_achievements achievement
    using progress
    where achievement.user_id = p_user_id and achievement.category_id = 'rain_trips'
      and achievement.threshold > progress.total
  )
  insert into public.user_achievements (user_id, category_id, level_id, threshold, progress, unlocked_at, updated_at)
  select p_user_id, 'rain_trips', levels.level_id, levels.threshold, progress.total, journey.ended_at, now()
  from levels
  join rainy_journeys journey on journey.position = levels.threshold
  cross join progress
  on conflict (user_id, category_id, level_id) do update set
    threshold = excluded.threshold,
    progress = excluded.progress,
    unlocked_at = excluded.unlocked_at,
    updated_at = excluded.updated_at;
end;
$$;

create or replace function public.refresh_profile_achievements(p_user_id uuid)
returns void
language plpgsql security definer
set search_path = public, pg_temp
as $$
begin
  perform public.refresh_profile_achievement_levels(p_user_id);
  perform public.refresh_profile_achievement_progress(p_user_id);
  perform public.refresh_profile_rain_achievement(p_user_id);
end;
$$;

create function public.claim_madrid_rain_refresh()
returns table (lease_token uuid, first_hour timestamptz, last_hour timestamptz)
language plpgsql security definer
set search_path = ''
as $$
declare
  source_start constant timestamptz := '2017-01-01 00:00:00+00';
  safe_end timestamptz := date_trunc('hour', now() - interval '8 hours', 'UTC');
  first_needed timestamptz;
  first_saved timestamptz;
  last_saved timestamptz;
  range_start timestamptz;
  range_end timestamptz;
begin
  if not exists (
    select 1 from public.madrid_rain_refresh refresh
    where refresh.next_attempt_at <= now()
    for update skip locked
  ) then
    return;
  end if;

  select date_trunc('hour', min(trip.started_at), 'UTC') - interval '1 hour'
  into first_needed
  from public.trips trip
  where trip.provider = 'bicimad' and trip.duration_seconds > 0
    and trip.origin_station_id <> trip.destination_station_id and trip.started_at < safe_end;

  select min(rain.hour_start), max(rain.hour_start) into first_saved, last_saved
  from public.madrid_hourly_rain rain;

  if first_needed is null then
    range_start := safe_end;
    range_end := safe_end;
  elsif first_saved is null or greatest(source_start, first_needed) < first_saved then
    range_start := greatest(source_start, first_needed, first_saved - interval '8760 hours');
    range_end := least(safe_end, first_saved);
  else
    range_start := last_saved + interval '1 hour';
    range_end := safe_end;
  end if;

  if range_start >= range_end then
    update public.madrid_rain_refresh set next_attempt_at = now() + interval '1 hour';
    return;
  end if;

  return query
  update public.madrid_rain_refresh refresh set
    next_attempt_at = now() + interval '15 minutes',
    lease_token = gen_random_uuid(),
    first_hour = range_start,
    last_hour = least(range_end, range_start + interval '8760 hours') - interval '1 hour'
  returning refresh.lease_token, refresh.first_hour, refresh.last_hour;
end;
$$;

create function public.store_madrid_rain_refresh(p_lease_token uuid, p_hours jsonb)
returns integer
language plpgsql security definer
set search_path = ''
as $$
declare
  batch public.madrid_rain_refresh%rowtype;
  inserted integer;
  first_wet timestamptz;
  last_wet timestamptz;
  profile_id uuid;
begin
  select * into batch from public.madrid_rain_refresh refresh
  where refresh.lease_token = p_lease_token for update;
  if not found then
    raise exception 'rain refresh lease expired';
  end if;

  -- The worker may send a contiguous prefix if recent hours are still missing.
  with written as (
    insert into public.madrid_hourly_rain (hour_start, rain_mm)
    select hour.hour_start, hour.rain_mm
    from jsonb_to_recordset(p_hours) as hour(hour_start timestamptz, rain_mm numeric)
    where hour.hour_start between batch.first_hour and batch.last_hour
    returning hour_start, rain_mm
  )
  select count(*)::integer,
    min(hour_start) filter (where rain_mm >= 0.1),
    max(hour_start) filter (where rain_mm >= 0.1)
  into inserted, first_wet, last_wet from written;

  if inserted <> jsonb_array_length(p_hours) or exists (
    select 1 from generate_series(batch.first_hour,
      batch.first_hour + (inserted - 1) * interval '1 hour', interval '1 hour') expected(hour_start)
    where not exists (select 1 from public.madrid_hourly_rain rain where rain.hour_start = expected.hour_start)
  ) or (
    inserted > 0 and batch.first_hour + inserted * interval '1 hour' <= batch.last_hour
    and exists (select 1 from public.madrid_hourly_rain rain where rain.hour_start > batch.last_hour)
  ) then
    raise exception 'invalid hourly rain coverage';
  end if;

  for profile_id in
    select distinct trip.user_id from public.trips trip
    where trip.provider = 'bicimad' and trip.duration_seconds > 0
      and trip.origin_station_id <> trip.destination_station_id
      and trip.started_at < last_wet + interval '2 hours'
      and trip.started_at + trip.duration_seconds * interval '1 second' > first_wet - interval '119 seconds'
    order by trip.user_id
  loop
    perform public.refresh_profile_rain_achievement(profile_id);
  end loop;

  update public.madrid_rain_refresh refresh set
    lease_token = null,
    next_attempt_at = case when batch.first_hour + inserted * interval '1 hour' > batch.last_hour
      then now() else now() + interval '1 hour' end
  where refresh.lease_token = p_lease_token;
  return inserted;
end;
$$;

revoke all on function public.madrid_journey_had_rain(timestamptz, timestamptz) from public, anon, authenticated;
revoke all on function public.profile_rainy_journeys(uuid) from public, anon, authenticated;
revoke all on function public.refresh_profile_rain_achievement(uuid) from public, anon, authenticated;
revoke all on function public.get_own_rainy_journeys() from public, anon, authenticated;
revoke all on function public.claim_madrid_rain_refresh() from public, anon, authenticated;
revoke all on function public.store_madrid_rain_refresh(uuid, jsonb) from public, anon, authenticated;
grant execute on function public.get_own_rainy_journeys() to authenticated;
grant execute on function public.claim_madrid_rain_refresh(),
  public.store_madrid_rain_refresh(uuid, jsonb) to service_role;
