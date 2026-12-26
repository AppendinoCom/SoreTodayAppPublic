import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/rest/rest_rules.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/exercise_completion.dart';
import 'package:soretoday/domain/workout_sheet/set_entry.dart';
import 'package:soretoday/domain/workout_sheet/sheet_progress.dart';
import 'package:soretoday/domain/workout_sheet/sheet_tips.dart';

final _at = DateTime.utc(2026, 12, 9, 9);

Slot _slot(String exercise, {int sets = 3, int warmups = 0, String? group}) =>
    Slot(
      id: 's.$exercise',
      exerciseId: exercise,
      sets: [
        for (var i = 0; i < warmups; i++)
          const PlannedSet(type: SetType.warmup),
        for (var i = 0; i < sets; i++) const PlannedSet(restSeconds: 90),
      ],
      supersetGroup: group,
    );

LoggedSet _set(int index, {SetType type = SetType.working}) =>
    LoggedSet(type: type, index: index, loggedAt: _at, weight: 80, reps: 8);

WorkoutExercise _done(
  String exercise,
  int sets, {
  DateTime? completedAt,
  int warmups = 0,
}) => WorkoutExercise(
  exerciseId: exercise,
  slotId: 's.$exercise',
  completedAt: completedAt,
  sets: [
    for (var i = 0; i < warmups; i++) _set(i, type: SetType.warmup),
    for (var i = 0; i < sets; i++) _set(i),
  ],
);

List<ExerciseSheet> _sheets(
  List<Slot> slots, [
  List<WorkoutExercise> done = const [],
]) => buildWorkoutSheets(
  plan: Routine(id: 'd', name: 'Day', slots: slots),
  workout: Workout(id: 'w', startedAt: _at, exercises: done),
);

SetDraft _draft({num? weight, int? reps, num? rir, SetEntry? onTick}) {
  final typed = SetEntry(weight: weight, reps: reps, rir: rir);
  return SetDraft(
    typed: typed,
    onTick: onTick ?? SetEntry(weight: weight ?? 80, reps: reps ?? 8, rir: rir),
  );
}

void main() {
  group('what counts as performed', () {
    test('a value typed into the load or the count', () {
      expect(performedEntry(_draft(weight: 85))?.weight, 85);
      expect(performedEntry(_draft(reps: 6))?.reps, 6);
    });

    test('the empty fields log what a tick would log', () {
      final entry = performedEntry(_draft(reps: 6))!;
      expect((entry.weight, entry.reps), (80, 6));
    });

    test('hints alone, RIR alone or no row at all are not a set', () {
      const hintsOnly = SetDraft(
        typed: SetEntry(),
        onTick: SetEntry(weight: 80, reps: 8),
      );
      expect(performedEntry(hintsOnly), isNull);
      expect(performedEntry(_draft(rir: 2)), isNull);
      expect(performedEntry(null), isNull);
    });

    test('a time or a distance typed counts as well', () {
      const timed = SetDraft(
        typed: SetEntry(seconds: 40),
        onTick: SetEntry(seconds: 40),
      );
      const run = SetDraft(
        typed: SetEntry(meters: 1000),
        onTick: SetEntry(meters: 1000, seconds: 300),
      );
      expect(performedEntry(timed)?.seconds, 40);
      expect(performedEntry(run)?.meters, 1000);
    });
  });

  group('completing an exercise', () {
    test('logs the open sets with something entered, in sheet order', () {
      final sheet = _sheets([_slot('bench')], [_done('bench', 1)]).single;
      final logged = setsToLogOnCompletion(sheet, {
        (type: SetType.working, index: 2): _draft(reps: 5),
        (type: SetType.working, index: 1): _draft(weight: 82.5),
        // Already logged: the draft is stale and not logged again.
        (type: SetType.working, index: 0): _draft(reps: 12),
      });
      expect([for (final (line, _) in logged) line.index], [1, 2]);
      expect(logged.first.$2.weight, 82.5);
    });

    test('sets with nothing entered stay unlogged', () {
      final sheet = _sheets([_slot('bench')]).single;
      final logged = setsToLogOnCompletion(sheet, {
        (type: SetType.working, index: 0): _draft(weight: 80, reps: 8),
        (type: SetType.working, index: 1): const SetDraft(
          typed: SetEntry(),
          onTick: SetEntry(weight: 80, reps: 8),
        ),
      });
      expect(logged, hasLength(1));
    });

    test('is offered once a working set is done or entered', () {
      final fresh = _sheets([_slot('bench', warmups: 1)]).single;
      final warmedUp = _sheets(
        [_slot('bench', warmups: 1)],
        [_done('bench', 0, warmups: 1)],
      ).single;
      final started = _sheets([_slot('bench')], [_done('bench', 1)]).single;
      final full = _sheets([_slot('bench')], [_done('bench', 3)]).single;
      final ended = _sheets(
        [_slot('bench')],
        [_done('bench', 2, completedAt: _at)],
      ).single;

      expect(canCompleteExercise(fresh), isFalse);
      expect(canCompleteExercise(fresh, hasEntered: true), isTrue);
      expect(canCompleteExercise(warmedUp), isFalse, reason: 'a skip');
      expect(canCompleteExercise(started), isTrue);
      expect(canCompleteExercise(full), isFalse);
      expect(canCompleteExercise(ended), isFalse);
    });
  });

  group('an exercise completed early', () {
    final slots = [_slot('bench'), _slot('row')];
    final sheets = _sheets(slots, [_done('bench', 2, completedAt: _at)]);
    final bench = sheets.first;

    test('is settled with the sets it has, and the next one is up', () {
      expect(bench.isEndedEarly, isTrue);
      expect(bench.isComplete, isFalse);
      expect(bench.isSettled, isTrue);
      expect((bench.doneCount, bench.totalCount), (2, 3));
      expect(bench.askedCount, 2);
      expect(activeSheetKey(sheets), 's.row/row');
      expect(nextSheetKey(sheets, bench.key), 's.row/row');
      expect(nextLine(bench), isNull);
    });

    test('asks the workout for no more than was done', () {
      final progress = WorkoutProgress.of(sheets);
      expect((progress.doneSets, progress.totalSets), (2, 5));
    });

    test('keeps its marker through JSON', () {
      final json = _done('bench', 2, completedAt: _at).toJson();
      expect(json['completedAt'], _at.toIso8601String());
      expect(WorkoutExercise.fromJson(json).completedAt, _at);
      expect(_done('bench', 2).toJson().containsKey('completedAt'), isFalse);
    });
  });

  test('warm-ups alone are named next to the count of sets', () {
    final warmedUp = WorkoutProgress.of(
      _sheets([_slot('a', warmups: 2)], [_done('a', 0, warmups: 2)]),
    );
    expect((warmedUp.doneSets, warmedUp.doneWarmups), (0, 2));
    expect(warmedUp.showsWarmups, isTrue);
    final working = WorkoutProgress.of(
      _sheets([_slot('a', warmups: 1)], [_done('a', 1, warmups: 1)]),
    );
    expect(working.showsWarmups, isFalse);
  });

  group('in a superset', () {
    final slots = [_slot('a', group: 'A'), _slot('b', group: 'A')];

    test('the partner goes on, its rounds passing the completed one', () {
      final sheets = _sheets(slots, [
        _done('a', 1, completedAt: _at),
        _done('b', 2),
      ]);
      final b = sheets.last;
      expect(canCompleteExercise(b), isTrue);
      expect(activeSheetKey(sheets), b.key);
      final decision = restAfterSet(
        sheets: sheets,
        sheet: b,
        line: b.lines[1],
        isFirstLog: true,
        timerEnabled: true,
      );
      expect(decision.openNow, b.key, reason: 'a is not reopened');
      expect(decision.rest, isNotNull);
    });
  });
}
