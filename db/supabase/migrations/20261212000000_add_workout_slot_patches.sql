-- Changes the lifter made to a program day's exercises for one workout only (app schema 27): a
-- JSON object of slot id to a JSON merge patch of slot fields, laid over the day as the run plans
-- it ("Edit sets" in a workout, kept for today only). Null for none; old apps send nothing.
alter table app.workouts
  add column slot_patches jsonb check (slot_patches is null or jsonb_typeof(slot_patches) = 'object');
