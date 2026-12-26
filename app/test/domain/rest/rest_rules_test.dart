import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/rest/rest_rules.dart';
import 'package:soretoday/domain/workout_sheet.dart';

typedef _Done = (SetType type, int index);

Slot _slot(
  String exercise, {
  List<Map<String, Object?>> warmups = const [],
  List<Map<String, Object?>> sets = const [],
  List<Map<String, Object?>> extensions = const [],
  String? superset,
  int? supersetRest,
}) => Slot.fromJson({
  'id': 's.$exercise',
  'exercise': exercise,
  'warmups': warmups,
  'sets': sets,
  'extensions': extensions,
  'superset': ?superset,
  'supersetRest': ?supersetRest,
});

/// The sheets of a workout on [slots] in which [done] is logged.
List<ExerciseSheet> _sheets(
  List<Slot> slots, {
  Map<String, List<_Done>> done = const {},
  Set<String> skipped = const {},
}) => buildWorkoutSheets(
  plan: Routine(id: 'd', name: 'Day', slots: slots),
  workout: Workout(
    id: 'w',
    startedAt: DateTime.utc(2026, 12, 5, 9),
    exercises: [
      for (final slot in slots)
        if (done.containsKey(slot.exerciseId) ||
            skipped.contains(slot.exerciseId))
          WorkoutExercise(
            exerciseId: slot.exerciseId,
            slotId: slot.id,
            isSkipped: skipped.contains(slot.exerciseId),
            sets: [
              for (final (type, index) in done[slot.exerciseId] ?? <_Done>[])
                LoggedSet(
                  type: type,
                  index: index,
                  loggedAt: DateTime.utc(2026, 12, 5, 9),
                ),
            ],
          ),
    ],
  ),
);

/// What happens after [exercise] logs the set [type]/[index], the last
/// entry of its `done`.
RestDecision _after(
  List<ExerciseSheet> sheets,
  String exercise,
  SetType type,
  int index, {
  bool isFirstLog = true,
  bool timerEnabled = true,
}) {
  final sheet = sheets.firstWhere((s) => s.exerciseId == exercise);
  return restAfterSet(
    sheets: sheets,
    sheet: sheet,
    line: sheet.lines.firstWhere((l) => l.type == type && l.index == index),
    isFirstLog: isFirstLog,
    timerEnabled: timerEnabled,
  );
}

const _w = SetType.working;

final _press = _slot(
  'press',
  warmups: [
    {'rest': 30},
    {},
  ],
  sets: [
    {'reps': '6-8', 'rest': 150},
    {'reps': '8-10', 'rest': 120},
  ],
);

final _fly = _slot(
  'fly',
  sets: [
    {'rest': 90},
    {'rest': 90},
  ],
  extensions: [
    {'type': 'drop', 'weightChange': '-25%'},
    {'type': 'drop', 'weightChange': '-25%'},
  ],
);

final _myo = _slot(
  'curl',
  sets: [
    {'rest': 60},
  ],
  extensions: [
    {'type': 'myoRep', 'rest': 5},
    {'type': 'myoRep', 'rest': 5},
  ],
);

void main() {
  group('a plain exercise', () {
    test('a warm-up rests its own time, or 15 s', () {
      final sheets = _sheets([_press]);
      expect(
        _after(sheets, 'press', SetType.warmup, 0).rest,
        const RestPlan(30, RestKind.warmup),
      );
      expect(
        _after(sheets, 'press', SetType.warmup, 1).rest,
        const RestPlan(defaultWarmupRestSeconds, RestKind.warmup),
      );
    });

    test('a working set rests its own time', () {
      final sheets = _sheets([_press]);
      expect(
        _after(sheets, 'press', _w, 0).rest,
        const RestPlan(150, RestKind.set),
      );
      final last = _after(sheets, 'press', _w, 1);
      expect(last.rest, const RestPlan(120, RestKind.set));
      expect(last.openNow, isNull);
    });

    test('an edit of a logged set starts nothing', () {
      final sheets = _sheets([_press]);
      expect(_after(sheets, 'press', _w, 0, isFirstLog: false).rest, isNull);
    });

    test('with the timer off nothing rests', () {
      final sheets = _sheets([_press]);
      expect(_after(sheets, 'press', _w, 0, timerEnabled: false).rest, isNull);
      expect(
        _after(sheets, 'press', SetType.warmup, 0, timerEnabled: false).rest,
        isNull,
      );
    });

    test('a set without a planned rest rests 90 s, a rest of 0 not at all', () {
      final sheets = _sheets([
        _slot('plank', sets: [{}]),
        _slot(
          'hang',
          sets: [
            {'rest': 0},
          ],
        ),
      ]);
      expect(
        _after(sheets, 'plank', _w, 0).rest,
        const RestPlan(defaultRestSeconds, RestKind.set),
      );
      expect(_after(sheets, 'hang', _w, 0).rest, isNull);
    });
  });

  group('set extensions', () {
    test('come right after the last working set', () {
      final sheets = _sheets([_fly]);
      expect(
        _after(sheets, 'fly', _w, 0).rest,
        const RestPlan(90, RestKind.set),
      );
      expect(_after(sheets, 'fly', _w, 1).rest, isNull);
    });

    test('drop sets follow each other; the last rests like a working set', () {
      final sheets = _sheets([_fly]);
      expect(_after(sheets, 'fly', SetType.drop, 0).rest, isNull);
      expect(
        _after(sheets, 'fly', SetType.drop, 1).rest,
        const RestPlan(90, RestKind.set),
      );
    });

    test('a drop set done out of order rests once the others are logged', () {
      final sheets = _sheets(
        [_fly],
        done: {
          'fly': [(SetType.drop, 1)],
        },
      );
      expect(
        _after(sheets, 'fly', SetType.drop, 0).rest,
        const RestPlan(90, RestKind.set),
      );
    });

    test('once the extensions are logged the last working set rests', () {
      final sheets = _sheets(
        [_fly],
        done: {
          'fly': [(SetType.drop, 0), (SetType.drop, 1)],
        },
      );
      expect(
        _after(sheets, 'fly', _w, 1).rest,
        const RestPlan(90, RestKind.set),
      );
    });

    test('myo-reps rest their own few seconds each', () {
      final sheets = _sheets([_myo]);
      expect(_after(sheets, 'curl', _w, 0).rest, isNull);
      expect(
        _after(sheets, 'curl', SetType.myoRep, 0).rest,
        const RestPlan(5, RestKind.set),
      );
      expect(
        _after(sheets, 'curl', SetType.myoRep, 1).rest,
        const RestPlan(5, RestKind.set),
      );
    });
  });

  group('a superset', () {
    final a = _slot('a', sets: [{}, {}], superset: 'A');
    final b = _slot('b', sets: [{}, {}], superset: 'A', supersetRest: 90);
    final after = _slot(
      'after',
      sets: [
        {'rest': 60},
      ],
    );

    test('moves on to the next exercise without a rest', () {
      final sheets = _sheets(
        [a, b, after],
        done: {
          'a': [(_w, 0)],
        },
      );
      final decision = _after(sheets, 'a', _w, 0);
      expect(decision.rest, isNull);
      expect(decision.openNow, 's.b/b');
    });

    test('rests after its last exercise and starts over at the first', () {
      final sheets = _sheets(
        [a, b, after],
        done: {
          'a': [(_w, 0)],
          'b': [(_w, 0)],
        },
      );
      final decision = _after(sheets, 'b', _w, 0);
      expect(decision.rest, const RestPlan(90, RestKind.superset));
      // The next round starts at once at the first exercise, not only
      // once the rest is over (the lifter saw the second one stay open).
      expect(decision.openNow, 's.a/a');
    });

    test('does not rest while the round is not done', () {
      final sheets = _sheets(
        [a, b, after],
        done: {
          'b': [(_w, 0)],
        },
      );
      final decision = _after(sheets, 'b', _w, 0);
      expect((decision.rest, decision.openNow), (null, null));
    });

    test('after the last round the rest runs and nothing reopens', () {
      final sheets = _sheets(
        [a, b, after],
        done: {
          'a': [(_w, 0), (_w, 1)],
          'b': [(_w, 0), (_w, 1)],
        },
      );
      final decision = _after(sheets, 'b', _w, 1);
      expect(decision.rest, const RestPlan(90, RestKind.superset));
      expect(decision.openNow, isNull);
    });

    test('with the timer off it still moves round', () {
      final sheets = _sheets(
        [a, b, after],
        done: {
          'a': [(_w, 0)],
          'b': [(_w, 0)],
        },
      );
      final decision = _after(sheets, 'b', _w, 0, timerEnabled: false);
      expect(decision.rest, isNull);
      expect(decision.openNow, 's.a/a');
    });

    test('passes over an exercise the lifter skipped', () {
      final sheets = _sheets(
        [a, b, after],
        done: {
          'a': [(_w, 0)],
        },
        skipped: {'b'},
      );
      final decision = _after(sheets, 'a', _w, 0);
      expect(decision.rest, const RestPlan(90, RestKind.superset));
      expect(decision.openNow, 's.a/a');
    });

    test('warm-ups inside it rest like any warm-up', () {
      final warm = _slot('warm', warmups: [{}], sets: [{}], superset: 'B');
      final other = _slot('other', sets: [{}], superset: 'B', supersetRest: 60);
      final decision = _after(
        _sheets([warm, other]),
        'warm',
        SetType.warmup,
        0,
      );
      expect(decision.rest, const RestPlan(15, RestKind.warmup));
      expect(decision.openNow, isNull);
    });

    test('a group of one is no superset', () {
      final alone = _slot(
        'alone',
        sets: [
          {'rest': 45},
        ],
        superset: 'C',
      );
      expect(
        _after(_sheets([alone]), 'alone', _w, 0).rest,
        const RestPlan(45, RestKind.set),
      );
    });
  });

  test('a cardio set rests only when the plan names a rest', () {
    Slot run(String id, Map<String, Object?> set) => Slot.fromJson({
      'id': 's.$id',
      'exercise': id,
      'input': 'distance',
      'sets': [set, set],
    });
    final sheets = _sheets([
      run('run', {'seconds': 1800}),
      run('row', {'seconds': 600, 'rest': 120}),
    ]);
    expect(_after(sheets, 'run', _w, 0).rest, isNull);
    expect(
      _after(sheets, 'row', _w, 0).rest,
      const RestPlan(120, RestKind.set),
    );
  });

  // Regression: stopping a cardio session with a warm-up logged it on the
  // warm-up set, which started the 15 s warm-up rest.
  test('a cardio warm-up rests only when the plan names a rest', () {
    Slot run(String id, Map<String, Object?> warmup) => Slot.fromJson({
      'id': 's.$id',
      'exercise': id,
      'input': 'distance',
      'warmups': [warmup],
      'sets': [
        {'seconds': 1200},
      ],
    });
    final sheets = _sheets([
      run('run', {'seconds': 300}),
      run('row', {'seconds': 300, 'rest': 60}),
    ]);
    const wu = SetType.warmup;
    expect(_after(sheets, 'run', wu, 0).rest, isNull);
    expect(
      _after(sheets, 'row', wu, 0).rest,
      const RestPlan(60, RestKind.warmup),
    );
  });

  test('the manual timer runs the first working rest, else 90 s', () {
    final sheets = _sheets([
      _press,
      _slot('plank', sets: [{}]),
      _slot('b', sets: [{}], superset: 'A', supersetRest: 75),
      _slot('c', sets: [{}], superset: 'A'),
    ]);
    expect(manualRest(sheets[0]), const RestPlan(150, RestKind.manual));
    expect(
      manualRest(sheets[1]),
      const RestPlan(defaultRestSeconds, RestKind.manual),
    );
    expect(manualRest(sheets[2]), const RestPlan(75, RestKind.manual));
  });
}
