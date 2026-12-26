type JsonRecord = Record<string, unknown>;

/** A planned set with its kind written out; the other fields are the document's. */
export type PlannedSet = JsonRecord & { type: string };

const isRecord = (value: unknown): value is JsonRecord =>
  typeof value === 'object' && value !== null && !Array.isArray(value);

const decode = (value: unknown, type?: string): PlannedSet[] =>
  (Array.isArray(value) ? value.filter(isRecord) : []).flatMap((entry) => {
    const { x, ...set } = entry;
    const repeat = typeof x === 'number' && x > 0 ? Math.floor(x) : 1;
    const typed = {
      ...set,
      type: type ?? (typeof set['type'] === 'string' ? set['type'] : 'working'),
    };
    return Array.from({ length: repeat }, () => ({ ...typed }));
  });

/** The sets of a slot in plan order: a run written once with `x` is that many sets. */
export function plannedSetsOf(slot: JsonRecord): PlannedSet[] {
  return [
    ...decode(slot['warmups'], 'warmup'),
    ...decode(slot['sets']),
    ...decode(slot['extensions']),
  ];
}

/** Whether a set is a part of a cardio session, not a set of its own. */
export const isCardioPart = (set: PlannedSet): boolean => isRecord(set['cardio']);

/** The sets that count as work: all but warm-ups and the parts of a cardio session. */
export const workSetsOf = (slot: JsonRecord): PlannedSet[] =>
  plannedSetsOf(slot).filter((set) => set.type !== 'warmup' && !isCardioPart(set));
