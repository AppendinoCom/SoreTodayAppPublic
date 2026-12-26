/** What the lifter sees of a workout's cardio at a glance (the app's `CardioTotals`). */
export interface CardioSetFacts {
  seconds: number | null;
  meters: number | null;
  heartRate: number | null;
}

/**
 * The distance and the average heart rate of the exercises done as cardio, each given by its sets:
 * one with a set of some distance or a heart rate. Warm-ups count, a warm-up jog was still run; the
 * average weighs each set by its time and is null when none has both.
 */
export function cardioTotals(exercises: readonly (readonly CardioSetFacts[])[]): {
  meters: number;
  heartRate: number | null;
} {
  const sets = exercises
    .filter((own) => own.some((set) => set.meters !== null || set.heartRate !== null))
    .flat();
  let beats = 0;
  let timed = 0;
  for (const { seconds, heartRate } of sets) {
    if (heartRate === null || !seconds) continue;
    beats += heartRate * seconds;
    timed += seconds;
  }
  return {
    meters: sets.reduce((sum, { meters }) => sum + (meters ?? 0), 0),
    heartRate: timed === 0 ? null : Math.round(beats / timed),
  };
}
