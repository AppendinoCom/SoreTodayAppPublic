-- When the lifter completed an exercise with planned sets left undone ("Complete exercise", app
-- schema 21). The sets not logged by then were not done: neither performed nor failed. Null for an
-- exercise not completed early; old apps send nothing and store null.
alter table app.workout_exercises
  add column completed_at timestamptz;
