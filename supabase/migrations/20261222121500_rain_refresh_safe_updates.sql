-- Supabase applies safeupdate to requests made through PostgREST.
create or replace function public.claim_madrid_rain_refresh()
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
    where refresh.singleton and refresh.next_attempt_at <= now()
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
    update public.madrid_rain_refresh refresh set next_attempt_at = now() + interval '1 hour'
    where refresh.singleton;
    return;
  end if;

  return query
  update public.madrid_rain_refresh refresh set
    next_attempt_at = now() + interval '15 minutes',
    lease_token = gen_random_uuid(),
    first_hour = range_start,
    last_hour = least(range_end, range_start + interval '8760 hours') - interval '1 hour'
  where refresh.singleton
  returning refresh.lease_token, refresh.first_hour, refresh.last_hour;
end;
$$;
