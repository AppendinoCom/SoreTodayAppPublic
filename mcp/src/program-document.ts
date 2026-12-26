import { randomUUID } from 'node:crypto';

/**
 * Programs as an assistant writes them, turned into the document the API keeps: ids are made where
 * they are left out, and an edit names only the days and weeks it changes, so a long program does
 * not have to be sent whole for one exercise.
 */

type JsonRecord = Record<string, unknown>;

export interface SlotInput extends JsonRecord {
  id?: string | undefined;
  exercise: string;
}
export interface DayInput {
  id?: string | undefined;
  name: string;
  note?: string | undefined;
  slots: SlotInput[];
}
export interface WeekInput {
  label?: string | undefined;
  kind?: string | undefined;
  note?: string | undefined;
  patches?: JsonRecord | undefined;
}
export interface NewProgram {
  name: string;
  effort?: 'on' | 'off' | undefined;
  days: DayInput[];
  weeks?: WeekInput[] | undefined;
}
export interface ProgramChange {
  name?: string | undefined;
  effort?: 'on' | 'off' | null | undefined;
  days?: DayInput[] | undefined;
  remove_days?: string[] | undefined;
  weeks?: (WeekInput & { week: number })[] | undefined;
  add_weeks?: WeekInput[] | undefined;
}

type NewId = () => string;

const isRecord = (value: unknown): value is JsonRecord =>
  typeof value === 'object' && value !== null && !Array.isArray(value);
const records = (value: unknown): JsonRecord[] =>
  Array.isArray(value) ? value.filter(isRecord) : [];

const defined = (value: JsonRecord): JsonRecord =>
  Object.fromEntries(Object.entries(value).filter(([, v]) => v !== undefined));

const dayOf = (day: DayInput, newId: NewId, before: JsonRecord = {}): JsonRecord => ({
  ...before,
  ...defined({ name: day.name, note: day.note }),
  id: day.id ?? newId(),
  slots: day.slots.map((slot) => ({ ...defined(slot), id: slot.id ?? newId() })),
});

export function newProgramDocument(program: NewProgram, newId: NewId = randomUUID): JsonRecord {
  return defined({
    id: newId(),
    name: program.name,
    effort: program.effort,
    days: program.days.map((day) => dayOf(day, newId)),
    weeks: (program.weeks ?? []).map((week) => defined({ ...week })),
  });
}

function changedDays(document: JsonRecord, change: ProgramChange, newId: NewId): JsonRecord[] {
  const days = records(document['days']);
  const removed = new Set(change.remove_days);
  const missing = [...removed].find((id) => !days.some((day) => day['id'] === id));
  if (missing !== undefined) throw new Error(`The program has no day "${missing}"`);
  const changes = new Map((change.days ?? []).map((day) => [day.id ?? newId(), day]));
  const kept = days
    .filter((day) => !removed.has(String(day['id'])))
    .map((day) => {
      const to = changes.get(String(day['id']));
      changes.delete(String(day['id']));
      return to === undefined ? day : dayOf(to, newId, day);
    });
  return [...kept, ...[...changes].map(([id, day]) => dayOf({ ...day, id }, newId))];
}

/** A patch replaces the one its slot had in the week; null takes it off. */
function changedWeek(week: JsonRecord, { patches, ...rest }: WeekInput): JsonRecord {
  if (patches === undefined) return { ...week, ...defined(rest) };
  const before = isRecord(week['patches']) ? week['patches'] : {};
  const merged = Object.entries({ ...before, ...patches }).filter(([, patch]) => patch !== null);
  return { ...week, ...defined(rest), patches: Object.fromEntries(merged) };
}

function changedWeeks(document: JsonRecord, change: ProgramChange): JsonRecord[] {
  const weeks = records(document['weeks']);
  for (const { week, ...to } of change.weeks ?? []) {
    const at = weeks[week - 1];
    if (at === undefined) throw new Error(`The program has ${weeks.length} weeks, not ${week}`);
    weeks[week - 1] = changedWeek(at, to);
  }
  return [...weeks, ...(change.add_weeks ?? []).map((week) => defined({ ...week }))];
}

/** The document with the change made; what the change does not name stays as it is. */
export function changedProgram(
  document: JsonRecord,
  change: ProgramChange,
  newId: NewId = randomUUID,
): JsonRecord {
  const { effort: before, ...rest } = document;
  const effort = change.effort === undefined ? before : (change.effort ?? undefined);
  return defined({
    ...rest,
    effort,
    name: change.name ?? document['name'],
    days: changedDays(document, change, newId),
    weeks: changedWeeks(document, change),
  });
}

/** What a program came to after a write: its days and slots by id, for the next edit. */
export function programOutline(document: JsonRecord) {
  return {
    weeks: records(document['weeks']).length,
    days: records(document['days']).map((day) => ({
      id: day['id'],
      name: day['name'],
      slots: records(day['slots']).map(({ id, exercise }) => ({ id, exercise })),
    })),
  };
}
