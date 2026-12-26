-- When a lifter deletes their training history, the server erases it too: the exercises and sets
-- are deleted and the workout keeps only what other devices need to drop theirs, its id and when it
-- was deleted. Nothing is left to bring such a workout back with, so a device that still has it has
-- to send all of it.
--
-- erased_at is the deleted_at of the deletion that was erased: a workout is erased while the two
-- are the same. Both columns stay when the workout comes back. erased_seq is the change number of
-- that deletion: a device that has not pulled that far still holds exercises and sets the server
-- knows nothing of, and is told of the deletion before it gets the workout anew.
-- Null for a workout that was never erased.
alter table app.workouts
  add column erased_at timestamptz,
  add column erased_seq bigint;
create index workouts_by_erased_seq on app.workouts (user_id, erased_seq)
  where erased_seq is not null;
