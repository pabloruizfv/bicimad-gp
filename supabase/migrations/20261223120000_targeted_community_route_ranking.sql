-- Walk only the connected stage sequences containing a departure from the
-- requested station. A neighbour must be the immediately adjacent valid stage.
create index if not exists trips_ranking_departures_idx
  on public.trips (origin_station_id, user_id)
  where provider = 'bicimad' and duration_seconds > 0 and origin_station_id <> destination_station_id;

create index if not exists trips_ranking_neighbours_idx
  on public.trips (user_id, started_at, id)
  where provider = 'bicimad' and duration_seconds > 0 and origin_station_id <> destination_station_id;

create or replace function public.get_community_route_ranking(
  p_origin_station_id text, p_destination_station_id text
)
returns table (
  user_id uuid, display_name text, username text, avatar_key text,
  duration_milliseconds bigint, direct_distance_meters double precision,
  started_at timestamptz, is_current_user boolean
)
language sql security definer stable set search_path = public, pg_temp
as $$
  with recursive participants as (
    select auth.uid() as user_id where auth.uid() is not null
    union
    select f.following_id from public.follows f
    where f.follower_id = auth.uid() and f.status = 'accepted'
  ), stages as not materialized (
    select t.*, t.started_at + t.duration_seconds * interval '1 second' as ended_at
    from public.trips t
    where t.provider = 'bicimad' and t.duration_seconds > 0
      and t.origin_station_id <> t.destination_station_id
  ), ancestors as (
    select s.user_id, s.id, s.started_at, s.origin_station_id
    from stages s join participants using (user_id)
    where s.origin_station_id = p_origin_station_id
    union
    select prev.user_id, prev.id, prev.started_at, prev.origin_station_id
    from ancestors a cross join lateral (
      select s.* from stages s where s.user_id = a.user_id
        and (s.started_at, s.id) < (a.started_at, a.id)
      order by s.started_at desc, s.id desc limit 1
    ) prev
    where prev.destination_station_id = a.origin_station_id
      and extract(epoch from a.started_at - prev.ended_at) between 0 and 119
  ), roots as (
    select a.* from ancestors a
    left join lateral (
      select s.* from stages s where s.user_id = a.user_id
        and (s.started_at, s.id) < (a.started_at, a.id)
      order by s.started_at desc, s.id desc limit 1
    ) prev on prev.destination_station_id = a.origin_station_id
      and extract(epoch from a.started_at - prev.ended_at) between 0 and 119
    where prev.id is null
  ), walk as (
    select s.*, s.id as journey_id, s.origin_station_id as journey_origin
    from roots r join stages s on s.id = r.id
    union all
    select n.*,
      case when n.destination_station_id = w.journey_origin then n.id else w.journey_id end,
      case when n.destination_station_id = w.journey_origin then n.origin_station_id else w.journey_origin end
    from walk w cross join lateral (
      select s.* from stages s where s.user_id = w.user_id
        and (s.started_at, s.id) > (w.started_at, w.id)
      order by s.started_at, s.id limit 1
    ) n
    where w.destination_station_id = n.origin_station_id
      and extract(epoch from n.started_at - w.ended_at) between 0 and 119
  ), best as (
    select distinct on (a.user_id) a.user_id, a.started_at,
      round(extract(epoch from b.ended_at - a.started_at) * 1000)::bigint as ms,
      case when a.id = b.id then a.direct_distance_meters
        when a.origin_latitude is not null and a.origin_longitude is not null
          and b.destination_latitude is not null and b.destination_longitude is not null
        then 12742000 * asin(sqrt(least(1.0,
          power(sin(radians(b.destination_latitude-a.origin_latitude)/2),2)
          + cos(radians(a.origin_latitude))*cos(radians(b.destination_latitude))
          * power(sin(radians(b.destination_longitude-a.origin_longitude)/2),2)
        ))) end as meters
    from walk a join walk b on b.journey_id = a.journey_id
      and (b.started_at,b.id) >= (a.started_at,a.id)
    where a.origin_station_id = p_origin_station_id
      and b.destination_station_id = p_destination_station_id
      and p_origin_station_id <> p_destination_station_id
    order by a.user_id, ms, a.started_at desc
  )
  select best.user_id, p.display_name, p.username, p.avatar_key, best.ms, best.meters,
    case when best.user_id = auth.uid() then best.started_at end, best.user_id = auth.uid()
  from best join public.profiles p on p.user_id = best.user_id
  order by best.ms;
$$;
