import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/previous_performance.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/progression/progression_rule.dart';
import 'package:soretoday/domain/run/week_kinds.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/previous_values.dart';
import 'package:soretoday/domain/workout_sheet/weekly_progress.dart';

import 'tips_support.dart';

const _intro = WeekEffort(kind: WeekKind.intro, isKindSet: true);
const _deload = WeekEffort(kind: WeekKind.deload, isKindSet: true);
const _normal = WeekEffort(previousRir: 3, isKindSet: true);

PreviousPerformance _in(WeekKind kind, int daysAgo, List<(num, int)> sets) =>
    PreviousPerformance(
      at: now.subtract(Duration(days: daysAgo, hours: 1)),
      weekKind: kind,
      sets: [
        for (final (index, (weight, reps)) in sets.indexed)
          logged(index, weight, reps, daysAgo: daysAgo),
      ],
    );

SetTip? _first(SlotTips tips) => tips.of(SetType.working, 0);

void main() {
  group('a workout in an intro week', () {
    test('the banner says intro, with the plan\'s RIR as a limit', () {
      final tips = tipsFor(
        plan(['8-10'], rir: 3),
        history: lastTime([(60, 10)]),
        week: _intro,
      );

      expect(tips.easyWeek, WeekKind.intro);
      expect(tips.deloadRir, 3);
      expect(tips.breakDays, isNull);
    });

    test('no push for more: the top of the range last time keeps the '
        'weight', () {
      final tips = tipsFor(
        plan(['8-10', '8-10']),
        history: lastTime([(60, 10), (60, 12)]),
        week: _intro,
      );

      expect(_first(tips)!.reason, TipReason.intro);
      expect(_first(tips)!.weight, 60);
      expect(tips.of(SetType.working, 1)!.weight, 60);
    });

    test('a set over its range today does not push the next one up', () {
      final tips = tipsFor(
        plan(['8-10', '8-10']),
        history: lastTime([(60, 9), (60, 9)]),
        today: [logged(0, 62.5, 14)],
        week: _intro,
      );

      final second = tips.of(SetType.working, 1)!;
      expect(second.reason, TipReason.intro);
      expect(second.weight, 62.5);
    });

    test('a set under its range today still lowers the next one', () {
      final tips = tipsFor(
        plan(['8-10', '8-10']),
        history: lastTime([(60, 9), (60, 9)]),
        today: [logged(0, 60, 5)],
        week: _intro,
      );

      expect(tips.of(SetType.working, 1)!.reason, TipReason.sessionDecrease);
    });

    test('never trained: a starting weight from the warm-ups, not a '
        'progression', () {
      final tips = tipsFor(
        plan(['8-10'], warmups: 1),
        today: [logged(0, 40, 8, type: SetType.warmup)],
        week: _intro,
      );
      final tip = _first(tips);

      expect(tip?.reason, anyOf(isNull, TipReason.warmupBased));
      expect(tips.easyWeek, WeekKind.intro);
    });

    test('no progression rule step', () {
      final tips = suggestSets(
        plan: plan(['5', '5']),
        grid: kgGrid,
        now: now,
        history: lastTime([(100, 5), (100, 5)]),
        week: _intro,
        rule: ProgressionRule.linear,
      );

      expect(_first(tips)!.reason, TipReason.intro);
      expect(_first(tips)!.weight, 100);
    });
  });

  group('a workout in a deload week', () {
    test('banner says deload, the weight is the deload share', () {
      final tips = tipsFor(
        plan(['8-10'], rir: 4),
        history: lastTime([(100, 10)]),
        week: _deload,
      );

      expect(tips.easyWeek, WeekKind.deload);
      expect(tips.deloadRir, 4);
      expect(_first(tips)!.reason, TipReason.deload);
      expect(_first(tips)!.weight, 70);
    });

    test('a marked deload without a RIR target still goes lighter', () {
      final tips = tipsFor(
        plan(['8-10'], rir: null),
        history: lastTime([(100, 10)]),
        week: _deload,
      );

      expect(tips.deloadRir, isNull);
      expect(_first(tips)!.weight, 80);
    });
  });

  group('normal → deload → normal', () {
    // Normal at 100 × 9, then a deload at 70 × 6: short of the range, and
    // lighter. The next normal week must go on from 100 × 9.
    final history = ExerciseHistory(
      sessions: [
        _in(WeekKind.normal, 14, [(100, 9)]),
        _in(WeekKind.deload, 7, [(70, 6)]),
      ],
    );

    test('the next normal week aims from the last normal week, with no '
        '"fell short, go lighter"', () {
      final tips = tipsFor(plan(['8-10']), history: history, week: _normal);

      expect(_first(tips)!.reason, TipReason.aimHigher);
      expect(_first(tips)!.weight, 100);
      expect(_first(tips)!.baseReps, 9);
    });

    test('the best set ignores the deload, even when it is the only '
        'recent one', () {
      expect(history.best(SetType.working, 0)!.weight, 100);
    });

    test('a deload heavier than usual does not replace the best set '
        'either', () {
      final heavy = ExerciseHistory(
        sessions: [
          _in(WeekKind.normal, 14, [(100, 9)]),
          _in(WeekKind.deload, 7, [(110, 3)]),
        ],
      );
      expect(heavy.best(SetType.working, 0)!.weight, 100);
    });

    test('placeholders show the normal week; the deload stays the last '
        'time', () {
      expect(previousValueOf(history, SetType.working, 0)!.weight, 100);
      expect(history.latest(SetType.working, 0)!.weight, 70);
    });
  });

  group('intro → normal', () {
    final history = ExerciseHistory(
      sessions: [
        _in(WeekKind.intro, 7, [(50, 10)]),
      ],
    );

    test('with nothing else, the intro week is the start to build on', () {
      expect(history.best(SetType.working, 0)!.weight, 50);
      expect(previousValueOf(history, SetType.working, 0)!.weight, 50);
      final tips = tipsFor(plan(['8-10']), history: history, week: _normal);
      expect(_first(tips)!.reason, TipReason.historyIncrease);
    });

    test('once a normal week exists, the intro week no longer counts', () {
      final later = ExerciseHistory(
        sessions: [
          ...history.sessions,
          _in(WeekKind.normal, 3, [(45, 9)]),
        ],
      );
      expect(later.best(SetType.working, 0)!.weight, 45);
    });

    test('a deload alone is never the start to build on', () {
      final only = ExerciseHistory(
        sessions: [
          _in(WeekKind.deload, 7, [(50, 10)]),
        ],
      );
      expect(only.best(SetType.working, 0), isNull);
    });
  });

  group('TrainingHistory tells the kind of each earlier workout', () {
    test('from the program the workout was done in', () {
      final program = Program.fromJson({
        'id': 'p',
        'name': 'P',
        'days': [
          {'id': 'd1', 'name': 'Day', 'slots': <Object?>[]},
        ],
        'weeks': [
          <String, Object?>{},
          {'kind': 'deload'},
        ],
      });
      Workout at(int week) => Workout(
        id: 'w$week',
        startedAt: now.subtract(Duration(days: 14 - week * 7)),
        position: ProgramPosition(
          programId: 'p',
          cycle: 1,
          weekNumber: week,
          dayId: 'd1',
        ),
        exercises: [
          WorkoutExercise(exerciseId: 'bench', sets: [logged(0, 100, 8)]),
        ],
      );
      final history = TrainingHistory(
        workouts: [at(1), at(2)],
        weekKinds: WeekKinds.of([program]),
      );

      expect(
        [for (final s in history.of('bench').sessions) s.weekKind],
        [WeekKind.normal, WeekKind.deload],
      );
    });
  });

  group('weekly progress', () {
    ProgramPosition at(int week) => ProgramPosition(
      programId: 'p',
      cycle: 1,
      weekNumber: week,
      dayId: 'd1',
    );
    final weekKinds = WeekKinds.of([
      Program.fromJson({
        'id': 'p',
        'name': 'P',
        'days': [
          {'id': 'd1', 'name': 'Day', 'slots': <Object?>[]},
        ],
        'weeks': [
          <String, Object?>{},
          <String, Object?>{},
          {'kind': 'deload'},
          <String, Object?>{},
        ],
      }),
    ]);
    final plan_ = Routine(
      id: 'd1',
      name: 'Push',
      slots: [
        Slot(id: 's', exerciseId: 'bench', sets: [work('6-8')]),
      ],
    );
    Workout done(int week, num weight) => Workout(
      id: 'w$week',
      startedAt: now.subtract(Duration(days: 30 - week * 7)),
      position: at(week),
      exercises: [
        WorkoutExercise(
          exerciseId: 'bench',
          slotId: 's',
          sets: [logged(0, weight, 8)],
        ),
      ],
    );
    ExerciseSheet sheet(int week, num weight) =>
        buildWorkoutSheets(plan: plan_, workout: done(week, weight)).single;

    test('a deload week is marked, not a step back', () {
      final progress = weeklyProgressOf(
        sheet(3, 70),
        position: at(3),
        earlier: [done(2, 100)],
        weekKinds: weekKinds,
      )!;
      expect(progress.weekKind, WeekKind.deload);
    });

    test('the week after a deload compares with the last normal week', () {
      final progress = weeklyProgressOf(
        sheet(4, 102.5),
        position: at(4),
        earlier: [done(2, 100), done(3, 70)],
        weekKinds: weekKinds,
      )!;
      expect(progress.previousWeek, 2);
      expect(progress.previousWeight, 100);
      expect(progress.isImprovement, isTrue);
      expect(progress.weekKind, WeekKind.normal);
    });
  });
}
