import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/choices/choice_presets.dart';
import 'package:soretoday/domain/choices/choice_progress.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/exercise_sessions.dart';
import 'package:soretoday/domain/stats/records.dart';

import 'choice_scale_test.dart' show assist;

final _day = DateTime.utc(2026, 12, 1);

ExerciseSession _session(int day, List<(String?, int?)> sets) =>
    ExerciseSession(
      workoutId: 'w$day',
      at: _day.add(Duration(days: day)),
      sets: [
        for (final (index, (label, reps)) in sets.indexed)
          LoggedSet(
            type: SetType.working,
            index: index,
            loggedAt: _day,
            weightText: label,
            reps: reps,
          ),
      ],
    );

void main() {
  // Moved from the Blue band (easiest) to Green over three workouts.
  final sessions = [
    _session(0, [('Blue', 10), ('Blue', 8)]),
    _session(3, [('Green', 6), ('Blue', 10)]),
    _session(6, [('Green', 9), ('chalk', 12), (null, 4)]),
  ];

  test('the progress is the hardest value of each workout', () {
    final points = choiceProgressOf(sessions, assist);
    expect(
      [for (final p in points) (p.label, p.difficulty, p.reps)],
      [('Blue', 0, 10), ('Green', 1, 6), ('Green', 1, 9)],
    );
  });

  test('records: the hardest value and the most reps at each value', () {
    final records = choiceRecordsOf(sessions, assist);
    expect((records.hardest?.label, records.hardest?.reps), ('Green', 9));
    expect(records.hardest?.workoutId, 'w6');
    expect(
      [for (final s in records.mostReps) (s.label, s.reps)],
      [('Green', 9), ('Blue', 10)],
    );
    expect(choiceRecordsOf(const [], assist).isEmpty, isTrue);
  });

  test('a renamed value keeps its history', () {
    final renamed = ChoiceScale(
      direction: ScaleDirection.easier,
      values: [
        assist.values[0],
        const ChoiceValue('Green band', formerLabels: ['Green']),
        assist.values[2],
      ],
    );
    expect(choiceRecordsOf(sessions, renamed).hardest?.label, 'Green band');
  });

  test('sets on a list make no fake weights, volume or one-rep max', () {
    final records = recordsOf(sessions);
    expect(records.weight, isNull);
    expect(records.oneRepMax, isNull);
    expect(sessions.first.volume, 0);
  });

  group('the tip', () {
    final planned = PlannedSet.fromJson(const {'reps': '6-10'});
    LoggedSet last(String label, int reps) => LoggedSet(
      type: SetType.working,
      index: 0,
      loggedAt: _day,
      weightText: label,
      reps: reps,
    );

    test('at the top of the range suggests the next harder value', () {
      final tip = choiceTipOf(
        assist,
        planned: planned,
        previous: last('Blue', 10),
      );
      expect((tip?.value.label, tip?.from, tip?.reps), ('Green', 'Blue', 10));
    });

    test('says nothing below the top, at the hardest or without a plan', () {
      expect(
        choiceTipOf(assist, planned: planned, previous: last('Blue', 9)),
        isNull,
      );
      expect(
        choiceTipOf(assist, planned: planned, previous: last('Yellow', 12)),
        isNull,
      );
      expect(
        choiceTipOf(assist, planned: null, previous: last('Blue', 12)),
        isNull,
      );
      expect(
        choiceTipOf(
          assist,
          planned: const PlannedSet(type: SetType.warmup),
          previous: last('Blue', 12),
        ),
        isNull,
      );
    });
  });

  test('the list of an exercise comes from the first plan that has it', () {
    Routine plan(String id, SetInputMode mode) => Routine(
      id: id,
      name: id,
      slots: [
        Slot(id: 's', exerciseId: 'pullup', inputMode: mode, choices: assist),
      ],
    );
    expect(
      choiceScaleFor('pullup', [
        plan('a', SetInputMode.numeric),
        plan('b', SetInputMode.choice),
      ]),
      isNotNull,
    );
    expect(choiceScaleFor('pullup', [plan('a', SetInputMode.text)]), isNull);
    expect(choiceScaleFor('row', [plan('b', SetInputMode.choice)]), isNull);
  });

  group('saved lists', () {
    test('built-in bands run from light to strong both ways', () {
      final assistance = builtInScale(BuiltInScale.assistanceBands);
      final resistance = builtInScale(BuiltInScale.resistanceBands);
      expect(assistance.direction, ScaleDirection.easier);
      expect(resistance.direction, ScaleDirection.harder);
      expect(assistance.values.first.label, resistance.values.first.label);
    });

    test('saving again under a name replaces that list', () {
      var saved = withSavedScale(const [], assist, 'Bands');
      saved = withSavedScale(saved, assist.copyWith(values: []), ' bands ');
      expect(saved, hasLength(1));
      expect(saved.single.values, isEmpty);
      expect(withSavedScale(saved, assist, '  '), same(saved));
      final stored = savedScalesJson(withSavedScale(saved, assist, 'Pins'));
      expect(savedScalesOf(stored).map((s) => s.name), ['bands', 'Pins']);
      expect(withoutSavedScale(savedScalesOf(stored), 'Pins'), hasLength(1));
    });

    test('a saved list leaves the former labels behind', () {
      final saved = withSavedScale(const [], assist, 'Bands');
      expect(saved.single.values.last.formerLabels, isEmpty);
    });

    test('anything stored that is not a named list is left out', () {
      expect(savedScalesOf(null), isEmpty);
      expect(savedScalesOf('x'), isEmpty);
      expect(
        savedScalesOf([
          {'values': <Object?>[]},
          5,
          {'name': 'A', 'values': <Object?>[]},
        ]).map((s) => s.name),
        ['A'],
      );
    });
  });
}
