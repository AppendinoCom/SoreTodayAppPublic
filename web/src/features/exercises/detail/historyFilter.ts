import type { ExerciseSession } from '../../../api/types';
import { planText } from '../../../text/planTexts';

/** Which sessions of an exercise to list, as the app's exercise_history_filter.dart. */
export type HistoryFilter =
  { kind: 'all' } | { kind: 'outside' } | { kind: 'cycle'; cycle: string; week: number | null };

type Placed = Pick<ExerciseSession, 'started_at' | 'program'>;

export interface CycleOption {
  /** The program and the run through it. */
  key: string;
  programId: string;
  programName: string | null;
  cycle: number;
  weeks: number[];
}

const keyOf = ({ program_id: id, cycle }: NonNullable<Placed['program']>) => `${id}:${cycle}`;

/** What the sessions can be narrowed to: the runs through programs, the one trained last first. */
export function filterOptions(sessions: readonly Placed[]) {
  const cycles = new Map<string, CycleOption & { latest: string }>();
  let hasOutside = false;
  for (const { program, started_at: at } of sessions) {
    if (program === null) {
      hasOutside = true;
      continue;
    }
    const key = keyOf(program);
    const known = cycles.get(key) ?? {
      key,
      programId: program.program_id,
      programName: program.name === null ? null : planText(program.name),
      cycle: program.cycle,
      weeks: [],
      latest: at,
    };
    if (!known.weeks.includes(program.week_number)) known.weeks.push(program.week_number);
    if (at > known.latest) known.latest = at;
    cycles.set(key, known);
  }
  const options: CycleOption[] = [...cycles.values()]
    .sort((a, b) => b.latest.localeCompare(a.latest))
    .map(({ key, programId, programName, cycle, weeks }) => ({
      key,
      programId,
      programName,
      cycle,
      weeks: weeks.sort((a, b) => a - b),
    }));
  return {
    cycles: options,
    hasOutside,
    /** Whether filtering can narrow the list at all. */
    canNarrow:
      options.length + (hasOutside ? 1 : 0) > 1 ||
      (options.length === 1 && (options[0]?.weeks.length ?? 0) > 1),
  };
}

export function matchesHistory({ program }: Placed, filter: HistoryFilter): boolean {
  if (filter.kind === 'all') return true;
  if (filter.kind === 'outside') return program === null;
  return (
    program !== null &&
    keyOf(program) === filter.cycle &&
    (filter.week === null || program.week_number === filter.week)
  );
}
