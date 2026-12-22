drop index public.madrid_hourly_rain_wet_hours_idx;

create index madrid_hourly_rain_wet_hours_idx
  on public.madrid_hourly_rain (hour_start) where rain_mm > 0.3;

create or replace function public.madrid_journey_had_rain(
  p_started_at timestamptz, p_ended_at timestamptz
)
returns boolean language sql stable set search_path = ''
as $$
  select exists (
    select 1 from public.madrid_hourly_rain rain
    where rain.rain_mm > 0.3
      and rain.hour_start >= date_trunc('hour', p_started_at, 'UTC') - interval '1 hour'
      and rain.hour_start < p_ended_at
  );
$$;

create or replace function public.store_madrid_rain_refresh(p_lease_token uuid, p_hours jsonb)
returns integer language plpgsql security definer set search_path = ''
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
  if not found then raise exception 'rain refresh lease expired'; end if;

  with written as (
    insert into public.madrid_hourly_rain (hour_start, rain_mm)
    select hour.hour_start, hour.rain_mm
    from jsonb_to_recordset(p_hours) as hour(hour_start timestamptz, rain_mm numeric)
    where hour.hour_start between batch.first_hour and batch.last_hour
    returning hour_start, rain_mm
  )
  select count(*)::integer, min(hour_start) filter (where rain_mm > 0.3),
    max(hour_start) filter (where rain_mm > 0.3)
  into inserted, first_wet, last_wet from written;

  if inserted <> jsonb_array_length(p_hours) or exists (
    select 1 from generate_series(batch.first_hour,
      batch.first_hour + (inserted - 1) * interval '1 hour', interval '1 hour') expected(hour_start)
    where not exists (select 1 from public.madrid_hourly_rain rain where rain.hour_start = expected.hour_start)
  ) or (
    inserted > 0 and batch.first_hour + inserted * interval '1 hour' <= batch.last_hour
    and exists (select 1 from public.madrid_hourly_rain rain where rain.hour_start > batch.last_hour)
  ) then raise exception 'invalid hourly rain coverage'; end if;

  if first_wet is not null then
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
  end if;

  update public.madrid_rain_refresh refresh set lease_token = null,
    next_attempt_at = case when batch.first_hour + inserted * interval '1 hour' > batch.last_hour
      then now() else now() + interval '1 hour' end
  where refresh.singleton and refresh.lease_token = p_lease_token;
  return inserted;
end;
$$;

do $$
declare existing_profile record;
begin
  for existing_profile in select profile.user_id from public.profiles profile order by profile.user_id loop
    perform public.refresh_profile_rain_achievement(existing_profile.user_id);
  end loop;
end;
$$;
