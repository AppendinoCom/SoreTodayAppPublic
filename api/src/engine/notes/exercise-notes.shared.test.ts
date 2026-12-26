import { describe, expect, it } from 'vitest';
import cases from '../../../../fixtures/exercise-notes.json' with { type: 'json' };
import { notesOfWorkout, orderedNotes, placesToSave, type ProgramPlace } from './exercise-notes.js';

/** The app's cases, run by its tests as well (`exercise_notes_shared_test.dart`). */

const at = (day: number) => `2026-12-${String(day).padStart(2, '0')}T09:00:00.000000Z`;
const noteOf = (note: { id: string; at: number; order: number | null }) => ({
  ...{ id: note.id, createdAt: at(note.at), sortOrder: note.order },
});
const placeOf = (
  place: { program: string; cycle: number; week: number; day: string } | null,
): ProgramPlace | null =>
  place && {
    ...{ programId: place.program, cycle: place.cycle },
    ...{ weekNumber: place.week, dayId: place.day },
  };

describe('the notes on an exercise', () => {
  it.each(cases.order)('stand in order: $name', ({ notes, expected }) => {
    expect(orderedNotes(notes.map(noteOf)).map(({ id }) => id)).toEqual(expected);
  });

  it.each(cases.place)('are placed: $name', ({ notes, want, placed }) => {
    const stored = notes.map(noteOf);
    const ordered = want.map((id) => stored.find((note) => note.id === id)!);
    const saved = placesToSave(ordered).map(({ id, place }) => [id, place]);
    expect(Object.fromEntries(saved)).toEqual(placed);
  });
});

describe('the notes of a workout', () => {
  it.each(cases.workout)('$name', ({ position, day, exercises, notes, expected }) => {
    const written = notes.map((note) => ({
      ...{ id: note.id, exerciseId: note.exercise, createdAt: at(note.at) },
      position: placeOf(note.position),
    }));
    const workout = {
      exerciseIds: exercises,
      day: at(day).slice(0, 10),
      position: placeOf(position),
    };
    const own = notesOfWorkout(workout, written, (moment) => moment.slice(0, 10));
    expect(own.map(({ id }) => id)).toEqual(expected);
  });
});
