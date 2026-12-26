import { useQuery } from '@tanstack/react-query';
import type { Program, Workout } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import type { ProgramDocument, SlotDocument } from '../../editor/model';
import { resolveProgramDay } from '../../editor/programResolve';
import { slotSets } from '../../editor/sets';
import { asksForEffort, effortOf, type EffortShown } from '../../prefs/effort';
import { usePreferences } from '../../prefs/PreferencesProvider';
import type { WorkoutSetTarget } from './useWorkoutDetail';

/** What a workout was planned by: its own plan, or its day of the program. */
export function plannedSlots(workout: Workout, program: ProgramDocument | undefined) {
  if (workout.plan) return (workout.plan.slots ?? []) as SlotDocument[];
  const { week_number, day_id } = workout;
  if (!program || week_number === null || day_id === null) return [];
  if (!program.days.some((day) => day.id === day_id)) return [];
  return resolveProgramDay(program, week_number, day_id).slots ?? [];
}

/** The slot a set belongs to: named by the target, or by the exercise it was logged in. */
function slotIdOf(workout: Workout, target: WorkoutSetTarget): string | null {
  if (target.mode === 'new' && target.slotId !== undefined) return target.slotId;
  const row = workout.exercises.find((exercise) =>
    target.mode === 'new'
      ? exercise.id === target.workoutExerciseId
      : exercise.sets.some((set) => set.id === target.set.id),
  );
  return row?.slot_id ?? null;
}

/**
 * How the form of a set asks for effort, null for not at all: only where the lifter tracks it and
 * the plan aims for it (the app's `asksForRir`), or where the set has it already.
 */
export function effortAsked(
  workout: Workout,
  slots: readonly SlotDocument[],
  target: WorkoutSetTarget | null,
  effort: EffortShown,
): EffortShown {
  if (target === null || effort === null) return null;
  if (target.mode === 'edit' && target.set.rir !== null) return effort;
  const slotId = slotIdOf(workout, target);
  const slot = slots.find((entry) => entry.id === slotId);
  return slot && asksForEffort(slotSets(slot).working) ? effort : null;
}

/** How effort shows on the page of a workout and in the form of one of its sets. */
export function useWorkoutEffort(workout: Workout, target: WorkoutSetTarget | null) {
  const { api } = useAuth();
  const { prefs } = usePreferences();
  const programId = workout.program_id;
  const program = useQuery({
    queryKey: ['program', programId],
    queryFn: () => api.get<Program>(`/v1/programs/${encodeURIComponent(programId ?? '')}`),
    enabled: programId !== null,
    retry: false,
  }).data?.document as ProgramDocument | undefined;
  const effort = effortOf(prefs, program?.effort ?? workout.plan?.effort);
  return { effort, asked: effortAsked(workout, plannedSlots(workout, program), target, effort) };
}
