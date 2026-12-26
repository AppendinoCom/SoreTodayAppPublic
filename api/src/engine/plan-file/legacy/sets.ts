import { entries, present, text, whole, type Entry } from './read.js';

/** `8`, `8-10` or free text (`AMRAP`), as the app's `RepTarget` writes it. */
function reps(value: unknown): string | undefined {
  if (value === null || value === undefined) return undefined;
  const label = String(value).trim();
  if (/^\d+$/.test(label)) return String(Number(label));
  const range = /^(\d+)-(\d+)$/.exec(label);
  if (range === null) return label;
  const [low, high] = [Number(range[1]), Number(range[2])];
  if (low > high) return label;
  return low === high ? String(low) : `${low}-${high}`;
}

/** v2 wrote `N/A` where a set has no target. */
const rir = (value: unknown): number | undefined => (typeof value === 'number' ? value : undefined);
const flag = (value: unknown): boolean | undefined =>
  typeof value === 'boolean' ? value : undefined;

function extensionType(set: Entry): string {
  if (text(set['weight-change']) !== undefined) return 'drop';
  if (whole(set['hold-seconds']) !== undefined) return 'hold';
  if (text(set['rom'])?.startsWith('partial')) return 'partial';
  if (set['allow-extra-sets'] === true) return 'myoRep';
  return 'extension';
}

/** Runs of identical sets are written once with a repeat count `x`. */
function runs(sets: Entry[]): Entry[] {
  const written: { set: Entry; key: string; count: number }[] = [];
  for (const set of sets) {
    const key = JSON.stringify(set);
    const last = written.at(-1);
    if (last?.key === key) last.count += 1;
    else written.push({ set, key, count: 1 });
  }
  return written.map(({ set, count }) => (count > 1 ? { x: count, ...set } : set));
}

/**
 * The planned sets of a v2 exercise entry in the three lists of a slot. In v2 the
 * `rest-seconds` of an intensity set is the rest before it; the number is kept as it is.
 */
export function plannedSets(entry: Entry): Record<string, Entry[]> {
  const warmups = entries(entry['warm-up-sets']).map((set) =>
    present({
      reps: reps(set['reps']),
      rest: whole(set['rest-seconds']),
      intensity: text(set['intensity']),
    }),
  );
  const working = entries(entry['working-sets']).map((set) =>
    present({
      reps: reps(set['rep-range']),
      rir: rir(set['rir']),
      rest: whole(set['rest-seconds']),
    }),
  );
  const extensions = entries(entry['last-intensity-sets']).map((set) =>
    present({
      type: extensionType(set),
      reps: reps(set['rep-range'] ?? set['reps']),
      rir: rir(set['rir']),
      rest: whole(set['rest-seconds']),
      weightChange: text(set['weight-change']),
      holdSeconds: whole(set['hold-seconds']),
      holdPosition: text(set['hold-position']),
      rom: text(set['rom']),
      tempo: text(set['tempo']),
      allowExtraSets: flag(set['allow-extra-sets']),
      positionChange: text(set['position-change']),
      technique: text(set['technique']),
    }),
  );
  return {
    ...(warmups.length > 0 && { warmups: runs(warmups) }),
    ...(working.length > 0 && { sets: runs(working) }),
    ...(extensions.length > 0 && { extensions: runs(extensions) }),
  };
}
