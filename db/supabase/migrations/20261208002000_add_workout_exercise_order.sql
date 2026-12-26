-- The order the lifter put a program day's exercises in for one workout (app schema 18): plan slot
-- ids, and `/exerciseId` for an exercise added outside the plan. Null keeps the plan's order. Old
-- apps send nothing and store null.
alter table app.workouts
  add column exercise_order jsonb check (exercise_order is null or jsonb_typeof(exercise_order) = 'array');
