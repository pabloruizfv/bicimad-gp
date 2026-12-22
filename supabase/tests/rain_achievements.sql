-- Run with the rain migration applied. Test data is rolled back.
begin;
insert into public.madrid_hourly_rain (hour_start, rain_mm) values
  ('2099-06-01 19:00+02', 0.1),
  ('2099-06-02 17:00+02', 1.4),
  ('2099-06-03 18:00+02', 0.09),
  ('2099-06-03 19:00+02', 0),
  ('2099-06-04 18:00+02', 0.4),
  ('2099-06-04 20:00+02', 0.6);

do $$
declare
  test_user uuid := gen_random_uuid();
  rainy_count integer;
begin
  if not public.madrid_journey_had_rain('2099-06-01 18:20+02', '2099-06-01 19:20+02')
    or public.madrid_journey_had_rain('2099-06-01 18:20+02', '2099-06-01 18:59+02')
    or public.madrid_journey_had_rain('2099-06-01 18:20+02', '2099-06-01 19:00+02')
    or not public.madrid_journey_had_rain('2099-06-02 18:20+02', '2099-06-02 18:50+02')
    or public.madrid_journey_had_rain('2099-06-02 19:00+02', '2099-06-02 19:45+02')
    or public.madrid_journey_had_rain('2099-06-03 18:20+02', '2099-06-03 19:30+02')
    or not public.madrid_journey_had_rain('2099-06-04 19:20+02', '2099-06-04 20:30+02') then
    raise exception 'Unexpected rainy journey classification';
  end if;

  if has_table_privilege('authenticated', 'public.madrid_hourly_rain', 'INSERT,UPDATE,DELETE')
    or has_function_privilege('authenticated', 'public.claim_madrid_rain_refresh()', 'EXECUTE')
    or has_function_privilege('authenticated', 'public.store_madrid_rain_refresh(uuid,jsonb)', 'EXECUTE')
    or has_function_privilege('authenticated', 'public.profile_rainy_journeys(uuid)', 'EXECUTE')
    or has_function_privilege('anon', 'public.get_own_rainy_journeys()', 'EXECUTE')
    or not has_function_privilege('authenticated', 'public.get_own_rainy_journeys()', 'EXECUTE') then
    raise exception 'Unexpected rain API privileges';
  end if;

  insert into auth.users (id) values (test_user);
  insert into public.trips (user_id, provider, source_trip_id,
    origin_station_id, origin_station_name, destination_station_id,
    destination_station_name, started_at, duration_seconds) values
    (test_user, 'bicimad', 'rain-1', '1', 'Sol', '2', 'Callao', '2099-06-01 18:20+02', 2400),
    (test_user, 'bicimad', 'rain-2', '2', 'Callao', '3', 'Gran Vía', '2099-06-01 19:01+02', 1140),
    (test_user, 'bicimad', 'rain-3', '3', 'Gran Vía', '1', 'Sol', '2099-06-03 18:20+02', 3600);

  select count(*) into rainy_count from public.profile_rainy_journeys(test_user);
  if rainy_count <> 1 then
    raise exception 'Expected one rainy journey from the connected stages, got %', rainy_count;
  end if;

  perform public.refresh_profile_rain_achievement(test_user);
  perform public.refresh_profile_rain_achievement(test_user);
  if not exists (
    select 1 from public.user_achievements
    where user_id = test_user and category_id = 'rain_trips' and level_id = 'graphite'
      and progress = 1 and unlocked_at = '2099-06-01 19:20+02'::timestamptz
  ) then
    raise exception 'Unexpected persisted progress for the connected stages';
  end if;
end;
$$;

rollback;
