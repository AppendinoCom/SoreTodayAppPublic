import type {
  CatalogExercise,
  LiveExercise,
  LiveSet,
  LiveWorkout,
  SetValues,
  SheetChange,
} from '../../api/types';
import type { SlotDocument } from '../../editor/model';
import type { LiveStore } from '../../live/liveStores';
import type { TypedSet } from '../../live/outbox/typedSets';
import { swappedExercise, type PickedExercise } from '../../live/planProjection';
import { addedExercise, withPending } from '../../live/projection';
import { manualRest, restAfterSet } from '../../live/rest/restRules';
import type { RestClock } from '../../live/rest/restTimer';
import {
  copiedText,
  editedValues,
  sameValues,
  shownValues,
  tickedValues,
  typedValues,
} from '../../live/sets/setEntry';
import type { SetUnits } from '../../live/sets/setText';
import { countedLines, isWarmup, nextIndex, placeOf, rowKey } from '../../live/types';
import { t } from '../../text/text';

/** How long a removed set or exercise can be brought back. */
const UNDO_MS = 7_500;

/** The workout as the page shows it now, and the settings it is trained by. */
export interface TrainingView {
  workout: LiveWorkout;
  units: SetUnits;
  timerEnabled: boolean;
}

export interface TrainingDeps {
  store: LiveStore;
  rest: RestClock;
  view(): TrainingView;
  newId(): string;
  /** Nothing of the exercise is done any more, or another took its place. */
  onAnew(exercise: LiveExercise): void;
  /** Says what was taken out, with a way back. */
  onRemoved(what: string, undo: () => void): void;
}

type SetType = LiveSet['type'];

const setPlace = (exercise: LiveExercise, line: Pick<LiveSet, 'type' | 'set_index'>) => ({
  ...placeOf(exercise),
  type: line.type,
  set_index: line.set_index,
});

/** What the lifter does in a workout in progress, turned into the changes the server is sent. */
export class Training {
  constructor(private readonly deps: TrainingDeps) {}

  private typed(exercise: LiveExercise, line: LiveSet): TypedSet | undefined {
    return this.deps.store.typed.snapshot()[rowKey(exercise.key, line)];
  }

  /** Keeps what a field holds as it is typed. */
  readonly type = (exercise: LiveExercise, line: LiveSet, part: TypedSet): void =>
    this.deps.store.typed.put(rowKey(exercise.key, line), {
      ...this.typed(exercise, line),
      ...part,
    });

  /**
   * Logs a set as its fields stand and answers the exercise to go on with when it is another one of
   * a superset; null when there is nothing in the set to log.
   */
  readonly tick = (exercise: LiveExercise, line: LiveSet): { open: string | null } | null => {
    const { units } = this.deps.view();
    const values = tickedValues(exercise, line, this.typed(exercise, line), units);
    return values && { open: this.log(exercise, line, values) };
  };

  private log(exercise: LiveExercise, line: LiveSet, values: SetValues): string | null {
    const { store, rest, view } = this.deps;
    const { workout, timerEnabled } = view();
    rest.close(workout.id);
    const change = { kind: 'log_set' as const, ...setPlace(exercise, line), values };
    store.outbox.push(change);
    store.typed.put(rowKey(exercise.key, line), null);
    // The page is drawn again later; what follows depends on the set being in already.
    const { exercises } = withPending(workout, [{ id: '', change }]);
    const now = exercises.find((other) => other.key === exercise.key) ?? exercise;
    const { rest: next, open } = restAfterSet({
      ...{ exercises, exercise: now, line, timerEnabled },
      isFirstLog: line.logged === null,
    });
    if (next)
      rest.start(next, {
        workoutId: workout.id,
        exerciseName: exercise.name ?? '',
        origin: setPlace(exercise, line),
      });
    return open === exercise.key ? null : open;
  }

  /** Saves what was changed in a logged set once its fields are left; emptied, it is taken back. */
  readonly commit = (exercise: LiveExercise, line: LiveSet): void => {
    const typed = this.typed(exercise, line);
    if (typed === undefined || line.logged === null) return;
    const { store, view } = this.deps;
    const values = editedValues(exercise, line, typed, view().units);
    const place = setPlace(exercise, line);
    if (values === null) store.outbox.push({ kind: 'unlog_set', ...place });
    else if (!sameValues(values, line.logged))
      store.outbox.push({ kind: 'log_set', ...place, values });
    store.typed.put(rowKey(exercise.key, line), null);
  };

  /** Takes a logged set back; what it held stays in its fields. */
  readonly untick = (exercise: LiveExercise, line: LiveSet): void => {
    if (line.logged === null) return;
    const { store, view } = this.deps;
    const shown = shownValues(line.logged, line, exercise, view().units);
    const kept = Object.fromEntries(Object.entries(shown).filter(([, text]) => text !== ''));
    store.outbox.push({ kind: 'unlog_set', ...setPlace(exercise, line) });
    store.typed.put(rowKey(exercise.key, line), kept);
  };

  /** Adds a set of a kind at the end of its group, with the values of `copy` in its fields. */
  readonly addSet = (exercise: LiveExercise, type: SetType, copy?: LiveSet): void => {
    const { store, view } = this.deps;
    const place = { type, set_index: nextIndex(exercise, type) };
    store.outbox.push({ kind: 'add_set', ...placeOf(exercise), ...place });
    if (!copy) return;
    const text = copiedText(exercise, copy, this.typed(exercise, copy), view().units);
    store.typed.put(rowKey(exercise.key, place), text);
  };

  readonly removeSet = (exercise: LiveExercise, line: LiveSet): void => {
    const { store, onRemoved } = this.deps;
    const row = rowKey(exercise.key, line);
    const typed = this.typed(exercise, line) ?? null;
    const change = { kind: 'remove_set' as const, ...setPlace(exercise, line) };
    const id = store.outbox.push(change, { holdMs: UNDO_MS });
    store.typed.put(row, null);
    onRemoved(t('Set removed'), () => {
      if (store.outbox.takeBack(id)) store.typed.put(row, typed);
    });
  };

  readonly skip = (exercise: LiveExercise): void =>
    void this.deps.store.outbox.push({
      kind: 'skip_exercise',
      ...placeOf(exercise),
      skipped: true,
    });

  /** Sets filled in and not ticked, which completing the exercise logs. */
  enteredIn(exercise: LiveExercise): LiveSet[] {
    const { units } = this.deps.view();
    return exercise.lines.filter(
      (line) =>
        line.logged === null &&
        typedValues(exercise, line, this.typed(exercise, line), units) !== null,
    );
  }

  /** Whether anything that counts was done in it; without that it can only be skipped. */
  canComplete(exercise: LiveExercise): boolean {
    return (
      countedLines(exercise).some((line) => line.logged !== null) ||
      this.enteredIn(exercise).some((line) => !isWarmup(line))
    );
  }

  /** Logs the sets that are filled in, with no rest after them. */
  readonly tickEntered = (exercise: LiveExercise): void => {
    const { store, view } = this.deps;
    for (const line of this.enteredIn(exercise)) {
      const values = tickedValues(exercise, line, this.typed(exercise, line), view().units);
      if (values === null) continue;
      store.outbox.push({ kind: 'log_set', ...setPlace(exercise, line), values });
      store.typed.put(rowKey(exercise.key, line), null);
    }
  };

  readonly complete = (exercise: LiveExercise): void => {
    this.tickEntered(exercise);
    this.deps.store.outbox.push({
      kind: 'complete_exercise',
      ...placeOf(exercise),
      completed: true,
    });
  };

  /** Goes on with an exercise that was skipped or completed early. */
  readonly reopen = (exercise: LiveExercise): void => {
    const { outbox } = this.deps.store;
    const place = placeOf(exercise);
    if (exercise.skipped) outbox.push({ kind: 'skip_exercise', ...place, skipped: false });
    if (exercise.completed_at !== null)
      outbox.push({ kind: 'complete_exercise', ...place, completed: false });
  };

  readonly reset = (exercise: LiveExercise): void => {
    const { store } = this.deps;
    store.typed.forget(exercise.key);
    store.outbox.push({ kind: 'reset_exercise', ...placeOf(exercise) });
    this.deps.onAnew(exercise);
  };

  /** Starts the whole workout over: nothing of it logged, skipped, added or swapped. */
  readonly startOver = (): void => {
    const { store, rest, view, onAnew } = this.deps;
    const { workout } = view();
    rest.stopFor(workout.id);
    store.typed.forget();
    store.outbox.push({ kind: 'reset_workout' });
    workout.exercises.forEach(onAnew);
  };

  /** Takes back what the day's Readiness did to the workout; what is logged stays. */
  readonly undoReadiness = (): void => void this.deps.store.outbox.push({ kind: 'undo_readiness' });

  /** Adds an exercise at the end, or answers the key of the one already there. */
  readonly addExercise = (picked: CatalogExercise): string => {
    const { store, view, newId } = this.deps;
    const { workout } = view();
    // Beside a program's plan an exercise is there once; it goes on there.
    const there = workout.is_free
      ? undefined
      : workout.exercises.find((other) => !other.slot_id && other.exercise_id === picked.id);
    if (there) return there.key;
    const slotId = workout.is_free ? newId() : null;
    const added = addedExercise(picked, slotId);
    store.outbox.push({ kind: 'add_exercise', exercise_id: picked.id, slot_id: slotId }, { added });
    return added.key;
  };

  /** Does another exercise in the slot, for good where the plan can take it; answers its key. */
  readonly swap = (exercise: LiveExercise, picked: PickedExercise, lasting: boolean): string => {
    const { store, view } = this.deps;
    const { exercise_id, slot_id } = placeOf(exercise);
    if (slot_id === null) return exercise.key;
    // The plan of a free workout is its own, so there the exercise is the planned one at once.
    const added = swappedExercise(exercise, picked, lasting || view().workout.is_free);
    const change = { kind: 'swap_exercise' as const, exercise_id, slot_id, to: picked.id, lasting };
    store.typed.forget(exercise.key);
    store.outbox.push(change, { added });
    this.deps.onAnew(exercise);
    return added.key;
  };

  /** Plans the sets still to come otherwise; what is logged stays. */
  readonly editSlot = (exercise: LiveExercise, edited: SlotDocument, lasting: boolean): void => {
    const { exercise_id, slot_id } = placeOf(exercise);
    if (slot_id === null) return;
    const slot = edited as Extract<SheetChange, { kind: 'edit_slot' }>['slot'];
    this.deps.store.outbox.push({ kind: 'edit_slot', exercise_id, slot_id, slot, lasting });
  };

  /** Writes a note on an exercise, or other words for the one of `id`. */
  readonly saveNote = ({ exercise_id }: LiveExercise, text: string, id: string | null): void =>
    void this.deps.store.outbox.push({ kind: 'save_note', exercise_id, note_id: id, text });

  readonly deleteNote = ({ exercise_id }: LiveExercise, id: string): void =>
    void this.deps.store.outbox.push({ kind: 'delete_note', exercise_id, note_id: id });

  readonly orderNotes = ({ exercise_id }: LiveExercise, ids: string[]): void =>
    void this.deps.store.outbox.push({ kind: 'order_notes', exercise_id, note_ids: ids });

  readonly noteWorkout = (text: string): void =>
    void this.deps.store.outbox.push({ kind: 'note_workout', text });

  readonly removeExercise = (exercise: LiveExercise): void => {
    const { store, onRemoved } = this.deps;
    const change = { kind: 'remove_exercise' as const, ...placeOf(exercise) };
    const id = store.outbox.push(change, { holdMs: UNDO_MS });
    onRemoved(t('{name} removed', { name: exercise.name ?? t('Exercise') }), () =>
      store.outbox.takeBack(id),
    );
  };

  readonly order = (places: string[]): void =>
    void this.deps.store.outbox.push({ kind: 'order_exercises', places });

  /** Starts the rest timer by hand, for the exercise the lifter is at. */
  readonly startRest = (exercise: LiveExercise): void =>
    this.deps.rest.start(manualRest(exercise), {
      workoutId: this.deps.view().workout.id,
      exerciseName: exercise.name ?? '',
      origin: null,
    });
}
