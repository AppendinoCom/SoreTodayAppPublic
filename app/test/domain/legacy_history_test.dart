import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/legacy/legacy_history_importer.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/program_resolver.dart';

import '../support/legacy_export_fixture.dart';

void main() {
  final history = importLegacyExport(legacyExportFixture);
  Workout workout(String id) => history.workouts.firstWhere((w) => w.id == id);
  List<String> exercisesOn(int cycle, int week) => [
    for (final slot in resolveRunDay(
      history.program,
      history.changes,
      cycle: cycle,
      weekNumber: week,
      dayId: 'd1',
    ).slots)
      slot.exerciseId,
  ];

  test('orders weeks and days by their names, not by key order', () {
    expect(
      [for (final day in history.program.days) day.name],
      ['Day 1: A', 'Day 2: B'],
    );
    expect(history.program.weeks, hasLength(2));
  });

  test('one day of the run is one workout, whatever its sessions', () {
    expect(
      [for (final workout in history.workouts) workout.id],
      ['p-c1-w2-d2', 'p-c1-w1-d1', 'p-c2-w1-d1', 'p-c2-w2-d1'],
    );
    final first = workout('p-c1-w1-d1');
    expect(first.completedAt, DateTime.utc(2026, 1, 5, 11));
    expect(first.position!.dayId, 'd1');
    expect(first.startedAt, DateTime.utc(2026, 1, 5, 10));
    final press = first.exercises.first;
    expect(press.slotId, 'd1.press');
    expect([for (final set in press.sets) set.weight], [20, 50]);
  });

  test('of several rows for one set the latest counts', () {
    final curl = workout('p-c1-w1-d1').exercises.last;
    expect(curl.exerciseId, 'curl');
    expect(curl.sets, hasLength(2));
    expect(curl.sets.first.weight, isNull);
    expect(curl.sets.first.weightText, 'Z');
    expect(curl.sets.last.weight, 14);
    expect(curl.sets.last.loggedAt, DateTime.utc(2026, 1, 7, 18));
  });

  test('takes the real time of a set that kept an old cycle date', () {
    final set = workout('p-c2-w1-d1').exercises.single.sets.single;
    expect(set.loggedAt, DateTime.utc(2026, 3, 2, 9));
    expect(set.modifiedAt, isNull);
  });

  test('swaps apply from their day on and can be undone', () {
    expect(exercisesOn(1, 2), ['press', 'curl']);
    expect(exercisesOn(2, 1), ['dip', 'curl']);
    expect(exercisesOn(2, 2), ['dip', 'hammer']);
    expect(exercisesOn(3, 1), ['dip', 'curl']);
  });

  test('a custom exercise brings its own sets', () {
    final day = resolveRunDay(
      history.program,
      history.changes,
      cycle: 2,
      weekNumber: 2,
      dayId: 'd1',
    );
    final hammer = day.slots.last;
    expect(hammer.id, 'd1.curl');
    expect(hammer.sets.single.reps!.label, '10-12');
    expect(hammer.restNote, '1 min');
    final exercise = history.program.exercises.firstWhere(
      (e) => e.id == 'hammer',
    );
    expect(exercise.primaryMuscles, ['Biceps']);
  });

  test('a substitute is logged under the slot it replaced', () {
    expect(workout('p-c2-w1-d1').exercises.single.slotId, 'd1.press');
    expect(workout('p-c2-w2-d1').exercises.single.slotId, 'd1.curl');
  });

  test('carries notes, the progress reset and the cycle', () {
    final note = history.notes.single;
    expect(note.exerciseId, 'press');
    expect(note.text, 'L3, ski handle');
    expect(note.position!.weekNumber, 1);
    expect(history.progressResets, {'dip': DateTime.utc(2026, 3)});
    expect(history.cycle, 2);
  });
}
