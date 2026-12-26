-- The health store another app recorded a workout in, for a workout the app imported from there
-- (app schema 24): 'apple_health' or 'health_connect'. Null for a workout logged in the app. It
-- travels with the workout, so every device, the API and MCP know where it came from; old apps send
-- nothing and store null.
alter table app.workouts
  add column imported_from text check (imported_from in ('apple_health', 'health_connect'));
