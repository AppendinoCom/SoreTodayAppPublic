-- The workout's Readiness mark (app schema 31; docs/wellness/READINESS_PLAN.md §11.8): a JSON
-- object `{level, band, score, removed, patched}` for a workout started kept at last time's
-- weights (`hold`) or made lighter (`lighter`) for the day's Readiness, with the sets and slots the
-- app changed so the lifter can undo it. Null for an ordinary workout; old apps send nothing.
--
-- Health data (GDPR article 9): the band and the score. The API never writes them to a log.
alter table app.workouts
  add column readiness jsonb check (readiness is null or jsonb_typeof(readiness) = 'object');
