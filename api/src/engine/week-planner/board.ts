import { addDays, weekdayOf, weekStart } from '../plan/week-plan.js';
import type { Region } from '../stats/muscles.js';
import { isHardNeed, type CardioNeed } from './cardio-budget.js';
import { BODY_PARTS, demandOf, HARD_ON_LEGS, isHeavyFor, partOf, type BodyPart } from './demand.js';
import { isHard, isProtected, isSkipped, type PlanItem } from './item.js';
import { clashes, MAJOR_REGIONS, type StrengthLoad } from './strength-load.js';

/** The week being planned and what each placement costs (the app's `week_board.dart`). */

/** What was trained on a day of this week so far. */
export interface DoneDay {
  day: string;
  /** What the lifting trained; null without lifting. */
  strength: StrengthLoad | null;
  cardioCount: number;
  hardCardio: boolean;
}

/** How fresh a part of the body is, 0 to 1. */
export type Freshness = (region: Region) => number;

export interface BoardInput {
  today: string;
  /** Days of the week with nothing at all. */
  minRestDays: number;
  done: readonly DoneDay[];
  /** The lifter's own items, planned around and left as they are. */
  fixed: readonly PlanItem[];
  now: Freshness;
  /** The mornings of the days after today; a day without one is read as fresh. */
  forecast: ReadonlyMap<string, Freshness>;
}

/** A penalty no placement should pay: it breaks a rule. */
export const BROKEN = 1000;
/** The same big muscles on days in a row. */
export const CLASH = 100;
const BACK_TO_BACK = 4;
const THREE_IN_A_ROW = 15;
const TIRED_TODAY = 50;
const TIRED_AHEAD = 30;
/** Muscles below this freshness are tired. */
const TIRED = 0.6;

const DAYS = [0, 1, 2, 3, 4, 5, 6] as const;
const seven = <T>(value: T): T[] => DAYS.map(() => value);

/** Days are indexes, 0 is Monday. */
export class WeekBoard {
  readonly days: readonly string[];
  readonly today: number;
  readonly strength = seven<StrengthLoad | null>(null);
  readonly cardio = seven(0);
  readonly hardCardio = seven(false);
  /** Days the lifter keeps for rest. */
  readonly reserved = seven(false);
  /** The order after the lifter's own items of each day. */
  readonly fixedOrder = seven(0);
  /** How hard the lifter's own activities are on the legs. */
  private readonly legDemand = seven(0);
  /** Days with an activity that matters, by the part it loads. */
  private readonly key: Record<BodyPart, boolean[]> = { legs: seven(false), upper: seven(false) };
  hasLiftedToday = false;
  hasCardioToday = false;

  constructor(private readonly input: BoardInput) {
    const monday = weekStart(input.today);
    this.days = DAYS.map((i) => addDays(monday, i));
    this.today = weekdayOf(input.today) - 1;
    const inWeek = (day: string) => this.days.includes(day);
    for (const done of input.done)
      if (inWeek(done.day) && done.day <= input.today) this.putDone(done);
    for (const item of input.fixed)
      if (inWeek(item.day) && item.day >= input.today) this.putFixed(item);
  }

  private putDone(done: DoneDay): void {
    const i = this.days.indexOf(done.day);
    if (done.strength !== null) {
      this.strength[i] = done.strength;
      if (i === this.today) this.hasLiftedToday = true;
    }
    this.addCardio(i, done.cardioCount, done.hardCardio);
    if (i === this.today && done.cardioCount > 0) this.hasCardioToday = true;
  }

  private putFixed(item: PlanItem): void {
    const i = this.days.indexOf(item.day);
    this.fixedOrder[i] = Math.max(this.fixedOrder[i] ?? 0, item.sort_order + 1);
    if (isSkipped(item)) return;
    const demand = demandOf(item);
    if (item.kind === 'rest') this.reserved[i] = true;
    if (item.kind === 'strength')
      this.strength[i] = { regions: new Set(MAJOR_REGIONS), legHeavy: demand.legs >= 0.5 };
    if (item.kind === 'cardio') {
      this.addCardio(i, 1, isHard(item) || demand.legs >= HARD_ON_LEGS);
      this.legDemand[i] = Math.max(this.legDemandAt(i), demand.legs);
    }
    const part = isProtected(item) ? partOf(item) : null;
    if (part !== null) this.key[part][i] = true;
  }

  addCardio(i: number, count: number, hard: boolean): void {
    this.cardio[i] = this.cardioAt(i) + count;
    this.hardCardio[i] = this.hardCardioAt(i) || hard;
  }

  /** The days from today to Sunday. */
  get open(): number[] {
    return DAYS.filter((i) => i >= this.today);
  }

  isEmpty(i: number): boolean {
    return this.strengthAt(i) === null && this.cardioAt(i) === 0;
  }

  /** Days of the week with nothing in them, past ones included. */
  get restDays(): number {
    return DAYS.filter((i) => this.isEmpty(i)).length;
  }

  get minRestDays(): number {
    return this.input.minRestDays;
  }

  /** The days lifting can still go on. */
  get openForStrength(): number[] {
    return this.open.filter(
      (i) =>
        this.strengthAt(i) === null &&
        this.reserved[i] !== true &&
        !(i === this.today && this.hasLiftedToday),
    );
  }

  strengthAt(i: number): StrengthLoad | null {
    return this.strength[i] ?? null;
  }
  cardioAt(i: number): number {
    return this.cardio[i] ?? 0;
  }
  hardCardioAt(i: number): boolean {
    return this.hardCardio[i] ?? false;
  }
  legsAt(i: number): boolean {
    return this.strengthAt(i)?.legHeavy ?? false;
  }
  private legDemandAt(i: number): number {
    return this.legDemand[i] ?? 0;
  }

  /** Whether an activity that matters for the part is on day `i` or one of the two after it. */
  private isBeforeKey(i: number, part: BodyPart): boolean {
    return this.key[part].slice(i, i + 3).includes(true);
  }

  /** What the lifting of the week costs as it stands. */
  strengthPenalty(): number {
    let score = 0;
    for (const i of DAYS) {
      const load = this.strengthAt(i);
      if (load === null) continue;
      const next = this.strengthAt(i + 1);
      if (next !== null) {
        score += clashes(load, next) ? CLASH : BACK_TO_BACK;
        if (this.strengthAt(i + 2) !== null) score += THREE_IN_A_ROW;
      }
      score += this.tiredPenalty(i, load) + this.aroundActivities(i, load);
    }
    return score + BROKEN * Math.max(0, this.minRestDays - this.restDays);
  }

  /** Lifting with its big muscles still tired, today or as forecast. */
  private tiredPenalty(i: number, load: StrengthLoad): number {
    if (i < this.today || (i === this.today && this.hasLiftedToday)) return 0;
    const isToday = i === this.today;
    const fresh = isToday ? this.input.now : this.input.forecast.get(this.days[i] ?? '');
    if (fresh === undefined) return 0;
    const least = Math.min(1, ...MAJOR_REGIONS.filter((r) => load.regions.has(r)).map(fresh));
    if (least >= TIRED) return 0;
    return isToday ? TIRED_TODAY : TIRED_AHEAD;
  }

  /**
   * Heavy legs with, or the day before, an activity hard on the legs clash; the day after costs a
   * little. Heavy work for the part a key activity loads in the 48 hours before it clashes too.
   */
  private aroundActivities(i: number, load: StrengthLoad): number {
    let score = 0;
    for (const part of BODY_PARTS)
      if (isHeavyFor(load, part) && this.isBeforeKey(i, part)) score += CLASH;
    const isHardDay = (day: number) => this.legDemandAt(day) >= HARD_ON_LEGS;
    if (!load.legHeavy) return score + (isHardDay(i) ? 10 : 0);
    if (isHardDay(i) || isHardDay(i + 1)) score += CLASH;
    return score + (isHardDay(i - 1) ? 25 : 0);
  }

  /** What putting a cardio session on day `i` costs. */
  cardioPenalty(need: CardioNeed, i: number): number {
    const isTaken = this.cardioAt(i) > 0 || this.reserved[i] === true;
    if (isTaken || (i === this.today && this.hasCardioToday)) return BROKEN;
    const takesRest = this.strengthAt(i) === null && this.restDays <= this.minRestDays;
    const score = takesRest ? BROKEN : 0;
    if (isHardNeed(need)) return score + this.hardPenalty(i);
    return score + (need.type === 'long' ? this.longPenalty(i) : this.easyPenalty(i));
  }

  private isUpperAt(i: number): boolean {
    return this.strengthAt(i) !== null && !this.legsAt(i);
  }

  private hasHardNeighbour(i: number): boolean {
    return this.hardCardioAt(i - 1) || this.hardCardioAt(i + 1);
  }

  private longPenalty(i: number): number {
    return (
      (this.strengthAt(i) === null ? 0 : 40) +
      (this.legsAt(i + 1) ? 20 : 0) +
      (this.hasHardNeighbour(i) ? 20 : 0) -
      (i >= 5 ? 5 : 0)
    );
  }

  private easyPenalty(i: number): number {
    let score = 0;
    if (this.strengthAt(i) !== null) score += this.legsAt(i) ? 10 : 6;
    if (this.hardCardioAt(i - 1) || this.legsAt(i - 1)) score -= 3;
    if (this.isUpperAt(i - 1) || this.isUpperAt(i + 1)) score -= 2;
    if (this.cardioAt(i - 1) > 0) score += 3;
    if (this.cardioAt(i + 1) > 0) score += 3;
    return score;
  }

  /** Never with, the day before or the day after heavy legs, nor on tired legs. */
  private hardPenalty(i: number): number {
    let score = 0;
    if (this.strengthAt(i) !== null) score += this.legsAt(i) ? CLASH : 30;
    if (this.legsAt(i + 1)) score += CLASH;
    if (this.legsAt(i - 1)) score += CLASH;
    if (this.hasHardNeighbour(i)) score += 60;
    if (i === this.today && this.input.now('legs') < TIRED) score += CLASH;
    if (this.key.legs[i] !== true && this.isBeforeKey(i, 'legs')) score += 60;
    return score;
  }
}
