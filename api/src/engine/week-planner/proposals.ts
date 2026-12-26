import { addDays, weekStart } from '../plan/week-plan.js';
import { daysBetween } from '../stats/period.js';
import { isHeavyFor, partOf, type BodyPart } from './demand.js';
import { activityOf, isProtected, isSkipped, type PlanItem } from './item.js';
import type { StrengthLoad } from './strength-load.js';

/**
 * What an activity that matters proposes about the program days near it (the app's
 * `program_proposals.dart`). A key activity keeps its day and the two before free of heavy work
 * for the part it loads; a race asks for lighter lifting in the two weeks before it.
 */

/** Days before a key activity without heavy work for its part. */
const PROTECTED_DAYS = 2;
const TAPER_DAYS = 14;

/** A program day in the week, after its moves. */
export interface ProgramSlot {
  day: string;
  dayId: string;
  title: string;
  load: StrengthLoad;
  /** A workout of it was started: it stays where it is. */
  isTrained: boolean;
}

export const PROPOSAL_KINDS = ['swap', 'milder', 'taper'] as const;

/** Trade the day with another one, keep it with less for the part, or fewer sets before a race. */
export interface ProgramProposal {
  kind: (typeof PROPOSAL_KINDS)[number];
  activity: PlanItem;
  slot: ProgramSlot;
  part: BodyPart;
  /** For a swap: where the day goes, and the program day that comes from there. */
  swapWith: string | null;
  other: ProgramSlot | null;
  /** For a taper: the share of the sets kept. */
  share: number;
}

/** The answer to a proposal is kept on the activity, one per program day. */
export const proposalKey = (day: string): string => `day:${day}`;

/** Sixty per cent of the sets from two weeks before a race, forty in the last one. */
export function taperShare(daysBefore: number): number {
  if (daysBefore < 1 || daysBefore > TAPER_DAYS) return 1;
  return daysBefore <= 7 ? 0.4 : 0.6;
}

export function isProtecting(activity: PlanItem, day: string): boolean {
  const before = daysBetween(day, activity.day);
  return before >= 0 && before <= PROTECTED_DAYS;
}

const isAnswered = (activity: PlanItem, day: string): boolean =>
  activityOf(activity)?.answers.has(proposalKey(day)) === true;

/** Whether the lifting by day keeps the protected days free, with no heavy legs two days running. */
function fits(week: ReadonlyMap<string, StrengthLoad>, protecting: readonly PlanItem[]): boolean {
  return [...week].every(([day, load]) => {
    const isInTheWay = protecting.some((activity) => {
      const part = partOf(activity);
      return part !== null && isProtecting(activity, day) && isHeavyFor(load, part);
    });
    return !isInTheWay && !(load.legHeavy && week.get(addDays(day, 1))?.legHeavy === true);
  });
}

/** The nearest day of the week the slot can trade with, a later one of two as near. */
function swapDay(
  slot: ProgramSlot,
  today: string,
  slots: readonly ProgramSlot[],
  protecting: readonly PlanItem[],
): { day: string; other: ProgramSlot | null } | null {
  const monday = weekStart(slot.day);
  const slotOn = (day: string) => slots.find((other) => other.day === day);
  const away = (day: string) => Math.abs(daysBetween(slot.day, day));
  const candidates = [0, 1, 2, 3, 4, 5, 6]
    .map((i) => addDays(monday, i))
    .filter((day) => day !== slot.day && day >= today && slotOn(day)?.isTrained !== true)
    .sort((a, b) => away(a) - away(b) || b.localeCompare(a));
  for (const day of candidates) {
    const other = slotOn(day) ?? null;
    const moved = new Map(slots.map((s) => [s.day, s.load]));
    moved.set(day, slot.load);
    if (other === null) moved.delete(slot.day);
    else moved.set(slot.day, other.load);
    if (fits(moved, protecting)) return { day, other };
  }
  return null;
}

export interface ProposalInput {
  today: string;
  slots: readonly ProgramSlot[];
  activities: readonly PlanItem[];
}

const PLAIN = { swapWith: null, other: null, share: 1 } as const;

/** What the first of `asked` in the way of the slot offers; null when none is. */
function conflictOf(
  slot: ProgramSlot,
  { today, slots }: ProposalInput,
  asked: readonly PlanItem[],
  protecting: readonly PlanItem[],
): ProgramProposal | null {
  for (const activity of asked) {
    const part = partOf(activity);
    if (part === null || !isProtecting(activity, slot.day) || !isHeavyFor(slot.load, part))
      continue;
    const swap = swapDay(slot, today, slots, protecting);
    if (swap === null) return { kind: 'milder', activity, slot, part, ...PLAIN };
    const { day: swapWith, other } = swap;
    return { kind: 'swap', activity, slot, part, swapWith, other, share: 1 };
  }
  return null;
}

/** Fewer sets on the day because of the first race near enough. */
function taperOf(slot: ProgramSlot, protecting: readonly PlanItem[]): ProgramProposal | null {
  const races = protecting.filter((a) => activityOf(a)?.importance === 'race');
  for (const activity of races) {
    const share = taperShare(daysBetween(slot.day, activity.day));
    if (share >= 1) continue;
    return { kind: 'taper', activity, slot, part: partOf(activity) ?? 'legs', ...PLAIN, share };
  }
  return null;
}

/** The one proposal about a day; none once an activity had its answer about it. */
function proposalOf(
  slot: ProgramSlot,
  input: ProposalInput,
  protecting: readonly PlanItem[],
): ProgramProposal | null {
  const answered = protecting.findIndex((activity) => isAnswered(activity, slot.day));
  if (answered >= 0) return conflictOf(slot, input, protecting.slice(0, answered), protecting);
  return conflictOf(slot, input, protecting, protecting) ?? taperOf(slot, protecting);
}

/** Every proposal not answered yet, the earliest day first, one per program day. */
export function proposalsFor(input: ProposalInput): ProgramProposal[] {
  const { today, slots, activities } = input;
  const protecting = activities.filter(
    (item) =>
      isProtected(item) &&
      !isSkipped(item) &&
      activityOf(item)?.isDone !== true &&
      item.day >= today,
  );
  return slots
    .filter((slot) => !slot.isTrained && slot.day >= today)
    .flatMap((slot) => proposalOf(slot, input, protecting) ?? [])
    .sort((a, b) => a.slot.day.localeCompare(b.slot.day));
}
