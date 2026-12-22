import { createClient } from "npm:@supabase/supabase-js@2.49.4";

const hourMs = 3_600_000;
const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
const serviceKey = JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS") ?? "{}").default
  ?? Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const admin = createClient(supabaseUrl, serviceKey, {
  auth: { persistSession: false, autoRefreshToken: false },
});

type RainLease = { lease_token: string; first_hour: string; last_hour: string };

async function loadRain({ first_hour, last_hour }: RainLease) {
  const firstHour = Date.parse(first_hour);
  const lastHour = Date.parse(last_hour);
  const day = (time: number) => new Date(time).toISOString().slice(0, 10);
  const url = new URL("https://archive-api.open-meteo.com/v1/archive");
  url.search = new URLSearchParams({
    latitude: "40.4168",
    longitude: "-3.7038",
    hourly: "rain",
    models: "ecmwf_ifs",
    timezone: "UTC",
    timeformat: "unixtime",
    // Open-Meteo timestamps the end of each accumulation period.
    start_date: day(firstHour + hourMs),
    end_date: day(lastHour + hourMs),
  }).toString();
  const response = await fetch(url, { signal: AbortSignal.timeout(10_000) });
  if (!response.ok) throw new Error(`Open-Meteo returned ${response.status}`);
  const { hourly } = await response.json();
  if (!Array.isArray(hourly?.time) || !Array.isArray(hourly?.rain) ||
    hourly.time.length !== hourly.rain.length) {
    throw new Error("Invalid hourly rain response");
  }

  const rainByHour = new Map<number, unknown>(hourly.time.map(
    (time: number, index: number) => [time * 1000 - hourMs, hourly.rain[index]],
  ));
  const hours: { hour_start: string; rain_mm: number }[] = [];
  for (let hour = firstHour; hour <= lastHour; hour += hourMs) {
    const rain = rainByHour.get(hour);
    if (typeof rain !== "number" || !Number.isFinite(rain) || rain < 0) break;
    hours.push({ hour_start: new Date(hour).toISOString(), rain_mm: rain });
  }
  return hours;
}

Deno.serve(async (request) => {
  if (request.method !== "POST") return new Response(null, { status: 405 });
  const isService = request.headers.get("apikey") === serviceKey;
  if (!isService) {
    const token = request.headers.get("Authorization")?.match(/^Bearer (\S+)$/i)?.[1];
    if (!token) return new Response(null, { status: 401 });
    const { data, error } = await admin.auth.getUser(token);
    if (error || !data.user) return new Response(null, { status: 401 });
  }

  let insertedHours = 0;
  try {
    // Bound the runtime while allowing the first refresh to catch up in batches.
    for (let batch = 0; batch < 4; batch++) {
      const { data, error } = await admin.rpc("claim_madrid_rain_refresh").maybeSingle<RainLease>();
      if (error) throw error;
      if (!data) break;

      const hours = await loadRain(data);
      const saved = await admin.rpc("store_madrid_rain_refresh", {
        p_lease_token: data.lease_token,
        p_hours: hours,
      });
      if (saved.error) throw saved.error;
      insertedHours += saved.data;
      if (hours.length === 0) break;
    }
    return Response.json({ insertedHours });
  } catch (error) {
    console.error("Madrid rain refresh failed", error);
    const message = (error as { message?: string })?.message;
    return Response.json({ insertedHours, ...(isService && { error: message }) }, { status: 502 });
  }
});
