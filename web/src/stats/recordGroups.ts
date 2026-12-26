import type { RecordEvent, RecordKind } from '../api/types';
import { dayOf } from './moment';

/** The records one exercise set in one workout: one entry of the timeline. */
export interface RecordGroup {
  key: string;
  exerciseId: string;
  name: string;
  workoutId: string;
  startedAt: string;
  day: string;
  muscles: readonly string[];
  /** The kind that says the most first. */
  events: RecordEvent[];
}

/** Which record of a set is told first when one set breaks several. */
const WEIGHT_OF_KIND: Record<RecordEvent['kind'], number> = {
  weight: 0,
  oneRepMax: 1,
  distance: 2,
  pace: 3,
  duration: 4,
  reps: 5,
  volume: 6,
};

type Event = Pick<RecordEvent, 'workout_id' | 'kind'>;

/** The events with the most telling one of each workout first, the workouts in their order. */
export function tellingFirst<T extends Event>(events: readonly T[]): T[] {
  const workouts = [...new Set(events.map((event) => event.workout_id))];
  return workouts.flatMap((id) =>
    events
      .filter((event) => event.workout_id === id)
      .sort((a, b) => WEIGHT_OF_KIND[a.kind] - WEIGHT_OF_KIND[b.kind]),
  );
}

/** Puts the records of an exercise in a workout together, in the order the events come. */
export function groupRecords(events: readonly RecordEvent[]): RecordGroup[] {
  const groups = new Map<string, RecordGroup>();
  for (const event of events) {
    const key = `${event.workout_id}:${event.exercise_id}`;
    const known = groups.get(key);
    if (known) {
      known.events.push(event);
      continue;
    }
    groups.set(key, {
      key,
      exerciseId: event.exercise_id,
      name: event.exercise_name ?? event.exercise_id,
      workoutId: event.workout_id,
      startedAt: event.started_at,
      day: dayOf(event.started_at),
      muscles: event.muscles,
      events: [event],
    });
  }
  return [...groups.values()].map((group) => ({ ...group, events: tellingFirst(group.events) }));
}

export interface RecordFilter {
  kind: RecordKind | '';
  muscle: string;
}

export const ANY_RECORD: RecordFilter = { kind: '', muscle: '' };

export const filterRecords = (
  events: readonly RecordEvent[],
  { kind, muscle }: RecordFilter,
): RecordEvent[] =>
  events.filter(
    (event) =>
      (kind === '' || event.kind === kind) && (muscle === '' || event.muscles.includes(muscle)),
  );

/** How many records there are of each of `keysOf`, the most first. */
export function countRecords(
  events: readonly RecordEvent[],
  keysOf: (event: RecordEvent) => readonly string[],
): { key: string; count: number }[] {
  const counts = new Map<string, number>();
  for (const event of events)
    for (const key of keysOf(event)) counts.set(key, (counts.get(key) ?? 0) + 1);
  return [...counts]
    .map(([key, count]) => ({ key, count }))
    .sort((a, b) => b.count - a.count || a.key.localeCompare(b.key));
}

/** The groups of one workout together, in the order they come. */
export function groupsByWorkout(
  groups: readonly RecordGroup[],
): { workoutId: string; startedAt: string; groups: RecordGroup[] }[] {
  const workouts = new Map<string, RecordGroup[]>();
  for (const group of groups) {
    const own = workouts.get(group.workoutId);
    if (own) own.push(group);
    else workouts.set(group.workoutId, [group]);
  }
  return [...workouts].map(([workoutId, own]) => ({
    workoutId,
    startedAt: own[0]?.startedAt ?? '',
    groups: own,
  }));
}
