import type { LiveExercise, LiveSet, LiveWorkout, SheetChange } from '../../../api/types';
import {
  inPart,
  isOver,
  isStarted,
  type PartClock,
  type Press,
} from '../../../live/cardio/partClock';
import { clockKey, type PartClocks } from '../../../live/cardio/partClocks';
import {
  deletedParts,
  partValues,
  resultByPart,
  sessionOf,
  type LiveSession,
  type SessionResult,
} from '../../../live/cardio/session';
import type { LiveStore } from '../../../live/liveStores';
import { placeOf, rowKey } from '../../../live/types';
import { t } from '../../../text/text';

/** How long a deleted segment can be brought back. */
const UNDO_MS = 7_500;

export interface CardioTrainingDeps {
  store: LiveStore;
  /** Says what was taken out, with the way back. */
  onRemoved(what: string, undo: () => void): void;
  clocks: PartClocks;
  workout(): LiveWorkout;
}

type LogValues = Extract<SheetChange, { kind: 'log_set' }>['values'];

/** The cardio of a workout in progress: its clocks, and the parts logged as they end. */
export class CardioTraining {
  constructor(private readonly deps: CardioTrainingDeps) {}

  private key(exercise: LiveExercise): string {
    return clockKey(this.deps.workout().id, exercise.key);
  }

  readonly clockOf = (exercise: LiveExercise, { guide }: LiveSession): PartClock =>
    this.deps.clocks.of(this.key(exercise), guide.parts);

  private log(exercise: LiveExercise, line: LiveSet, values: LogValues): void {
    const { outbox, typed } = this.deps.store;
    const place = { ...placeOf(exercise), type: line.type, set_index: line.set_index };
    outbox.push({ kind: 'log_set', ...place, values });
    typed.put(rowKey(exercise.key, line), null);
  }

  /** Logs the parts that ended since the last look, but one logged by hand already. */
  private logEnded(exercise: LiveExercise, session: LiveSession, clock: PartClock): void {
    const { done } = clock;
    const key = this.key(exercise);
    const seen = Math.min(this.deps.clocks.of(key, session.guide.parts).seen ?? 0, done.length);
    // One ended twice is logged once, and one deleted since stays away, after a reload too.
    this.deps.clocks.see(key, done.length);
    if (session.isPlain) return;
    const { guide, lines } = session;
    done.slice(seen).forEach((seconds, after) => {
      const at = seen + after;
      const line = lines[at];
      if (line && line.logged === null)
        this.log(exercise, line, partValues(seconds, guide.parts[at]!, guide.goal));
    });
    // With one of its parts deleted no last set ends the exercise by itself.
    const lacksOne = deletedParts(lines, { done, seen }).size > 0;
    if (done.length > seen && isOver(clock) && lacksOne) this.complete(exercise);
  }

  private complete(exercise: LiveExercise, holdMs?: number): string {
    const change = { kind: 'complete_exercise' as const, ...placeOf(exercise), completed: true };
    return this.deps.store.outbox.push(change, holdMs === undefined ? {} : { holdMs });
  }

  /** What the lifter pressed. */
  readonly press = (exercise: LiveExercise, session: LiveSession, press: Press): void =>
    this.logEnded(
      exercise,
      session,
      this.deps.clocks.press(this.key(exercise), session.guide.parts, press),
    );

  /** Time went on: the parts that are over end and are logged. */
  readonly look = (exercise: LiveExercise, session: LiveSession): void =>
    this.logEnded(
      exercise,
      session,
      this.deps.clocks.settle(this.key(exercise), session.guide.parts),
    );

  /**
   * Logs the session as the lifter says it was. One ended before its last part is completed with
   * what was done, one with a part deleted without it; plain cardio fills in the set it is at.
   */
  readonly save = (exercise: LiveExercise, session: LiveSession, result: SessionResult): void => {
    const { clocks } = this.deps;
    const { guide, lines, isPlain } = session;
    const key = this.key(exercise);
    const clock = clocks.press(key, guide.parts, 'finish');
    const deleted = deletedParts(lines, clock);
    clocks.see(key, clock.done.length);
    const isKept = (_: unknown, at: number) => !deleted.has(at);
    const kept = lines.filter(isKept);
    const done = clock.done.filter(isKept);
    const results = resultByPart(guide.parts.filter(isKept), { done }, result);
    results.forEach((values, at) => kept[at] && this.log(exercise, kept[at], values));
    if (isPlain) clocks.forget(this.deps.workout().id, exercise.key);
    else if (results.length < lines.length) this.complete(exercise);
  };

  /** Corrects a session that is done: its parts keep their share of the time. */
  readonly correct = (exercise: LiveExercise, result: SessionResult): void => {
    const logged = exercise.lines.filter((line) => line.logged !== null);
    const parts = (exercise.guide?.parts ?? []).filter((_, at) => exercise.lines[at]?.logged);
    const done = logged.map((line) => line.logged?.seconds ?? 0);
    resultByPart(parts, { done }, result).forEach((values, at) => {
      const line = logged[at];
      if (line) this.log(exercise, line, values);
    });
  };

  /** Corrects one finished part and leaves the others as they are. */
  readonly correctPart = (
    exercise: LiveExercise,
    line: LiveSet,
    { seconds, meters, details }: SessionResult,
  ): void => this.log(exercise, line, { seconds, meters, cardio: details });

  /**
   * Deletes one finished part. A session that was over stays over with the parts left; without any
   * it begins anew.
   */
  readonly removePart = (exercise: LiveExercise, line: LiveSet): void => {
    const { store, clocks, onRemoved, workout } = this.deps;
    const isLast = exercise.lines.every((each) => each.logged === null || each === line);
    const wasOver = sessionOf(exercise) === null;
    const change = { ...placeOf(exercise), type: line.type, set_index: line.set_index };
    const held = [store.outbox.push({ kind: 'unlog_set', ...change }, { holdMs: UNDO_MS })];
    if (wasOver && !isLast) held.push(this.complete(exercise, UNDO_MS));
    if (wasOver && isLast) clocks.forget(workout().id, exercise.key);
    onRemoved(t('Segment deleted'), () => held.every((id) => store.outbox.takeBack(id)));
  };

  private running(): [LiveExercise, LiveSession, PartClock][] {
    return this.deps.workout().exercises.flatMap((exercise) => {
      const session = sessionOf(exercise);
      if (session === null) return [];
      const clock = this.clockOf(exercise, session);
      return isStarted(clock) && !isOver(clock) ? [[exercise, session, clock]] : [];
    });
  }

  isRunning(): boolean {
    return this.running().length > 0;
  }

  /** The workout is being finished: what still runs ends now, with the time it took. */
  endAll(now: number): void {
    for (const [exercise, session, clock] of this.running()) {
      const seconds = inPart(clock, now);
      this.press(exercise, session, 'finish');
      const [line] = session.lines;
      if (session.isPlain && line && line.logged === null)
        this.log(exercise, line, { seconds: Math.max(1, seconds) });
    }
  }

  /** The exercise begins anew, or another took its place. */
  readonly forget = (exercise: LiveExercise): void => {
    this.deps.clocks.forget(this.deps.workout().id, exercise.key);
  };
}
