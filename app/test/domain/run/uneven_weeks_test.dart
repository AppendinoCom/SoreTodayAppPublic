import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/analysis/plan_week.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/run/day_status.dart';
import 'package:soretoday/domain/run/run_calendar.dart';
import 'package:soretoday/domain/run/run_progress.dart';
import 'package:soretoday/domain/run/run_rules.dart';
import 'package:soretoday/domain/run/week_leftover.dart';
import 'package:soretoday/domain/today/today_outlook.dart';
import 'package:soretoday/domain/today/upcoming_sources.dart';
import 'package:soretoday/domain/week_plan/week_plan.dart';
import 'package:soretoday/domain/week_plan/workout_reminder.dart';
import 'package:soretoday/domain/week_planner/program_week.dart';
import 'package:soretoday/domain/week_planner/strength_sources.dart';

import '../../support/uneven_program.dart';

/// `rest`, or the week, the day and the weekday it falls on: `2/d1 on 1`.
String _said(Upcoming item) {
  final position = item.position;
  if (position == null) return item.kind.name;
  final on = item.day == null ? '' : ' on ${item.day!.weekday}';
  return '${position.weekNumber}/${position.dayId}$on';
}

/// What the program says on day [on] (from [firstMonday]).
({List<String> today, List<String> next, List<String> missed}) _view(
  RunProgress progress,
  int on, {
  bool trainedToday = false,
  bool trainedYesterday = true,
  List<DayMove> moves = const [],
}) {
  final view = programView(
    progress,
    firstMonday.addDays(on),
    trainedToday: trainedToday,
    trainedYesterday: trainedYesterday,
    moves: moves,
  );
  return (
    today: view.today.map(_said).toList(),
    next: view.upcoming.map(_said).toList(),
    missed: view.missedYesterday.map(_said).toList(),
  );
}

void main() {
  final weekOne = alternatingWeek(1);

  group('a day without exercises in a week', () {
    test('is no training day of it, a week with them has it', () {
      final progress = runOf(alternatingProgram, const []);
      List<String> daysOf(int week) => [
        for (final day in progress.trainingDays)
          if (day.weekNumber == week) day.dayId,
      ];
      expect(daysOf(1), ['d1', 'd2', 'd3', 'd4', 'd5']);
      expect(daysOf(2), ['d1', 'd2', 'd3', 'd4', 'd5', 'd6']);
      expect(progress.statusOf(1, 'd6'), DayStatus.rest);
      expect(canMoveUpNextTo(progress, 1, 'd6'), isFalse);
      expect(canSkip(progress, 1, 'd6'), isFalse);
    });

    test('is not shown in it; a day of rest and a trained one are', () {
      final progress = runOf(alternatingProgram, const []);
      expect(progress.isInWeek(1, 'd6'), isFalse);
      expect(progress.isInWeek(2, 'd6'), isTrue);
      expect(progress.isInWeek(1, 'd7'), isTrue);
      expect(
        runOf(alternatingProgram, const [(1, 'd6', 5)]).isInWeek(1, 'd6'),
        isTrue,
      );
    });

    test('is stepped over and keeps no week from being done', () {
      final progress = runOf(alternatingProgram, weekOne);
      expect((progress.next!.weekNumber, progress.next!.dayId), (2, 'd1'));
      expect(progress.isWeekDone(1), isTrue);
      expect(progress.weekTally(1), (done: 5, skipped: 0, total: 5));
      expect(
        restOfWeekFrom(
          runOf(alternatingProgram, weekOne.take(3).toList()),
          progress.run.position(1, 'd4'),
        ).map((day) => day.dayId),
        ['d4', 'd5'],
      );
    });

    test('keeps no program from being done', () {
      final progress = runOf(shrinkingProgram, [
        for (final week in [1, 2])
          for (final day in ['d1', 'd2', 'd3', 'd4']) (week, day, 0),
        for (final week in [3, 4])
          for (final day in ['d1', 'd3']) (week, day, 1),
      ]);
      expect(progress.isCycleDone, isTrue);
      expect(progress.completedCount, 12);
    });

    test('is no leftover of a week begun before', () {
      final leftover = weekLeftoverOf(
        runOf(alternatingProgram, weekOne.take(4).toList()),
        now: firstMonday.addDays(7).at(9, 0),
        utcOffsetMinutes: 0,
        firstWeekday: 1,
      )!;
      expect(leftover.days.map((day) => day.dayId), ['d5']);
    });

    test('adds nothing to the analysis of the week', () {
      List<String> daysOf(Program program, int week) => [
        for (final day in weekOfProgram(program, week).days) day.id,
      ];
      expect(daysOf(alternatingProgram, 1), hasLength(5));
      expect(daysOf(alternatingProgram, 2), hasLength(6));
      expect(daysOf(shrinkingProgram, 3), ['d1', 'd3']);
    });
  });

  group('the weekday of a day without exercises', () {
    test('is free, and the next week begins on its Monday', () {
      final saturday = _view(runOf(alternatingProgram, weekOne), 5);
      expect(saturday.today, ['rest']);
      expect(saturday.next, ['2/d1 on 1', '2/d2 on 2']);
    });

    test('is trained in a week that has the day', () {
      final done = [...weekOne, ...alternatingWeek(2).take(5)];
      final saturday = _view(runOf(alternatingProgram, done), 12);
      expect(saturday.today, ['2/d6']);
      expect(saturday.next, ['3/d1 on 1', '3/d2 on 2']);
    });

    test('does not hurry the later weeks on', () {
      final done = [
        for (final week in [1, 2])
          for (final (index, day) in ['d1', 'd2', 'd3', 'd4'].indexed)
            (week, day, (week - 1) * 7 + const [0, 1, 3, 4][index]),
      ];
      final monday = _view(runOf(shrinkingProgram, done), 14);
      expect(monday.today, ['3/d1']);
      expect(monday.next, ['3/d3 on 4', '4/d1 on 1']);
      final tuesday = _view(
        runOf(shrinkingProgram, [...done, (3, 'd1', 14)]),
        15,
      );
      expect(tuesday.today, ['rest']);
      expect(tuesday.next, ['3/d3 on 4', '4/d1 on 1']);
    });

    test('was not missed yesterday', () {
      final done = runOf(alternatingProgram, weekOne);
      expect(_view(done, 6, trainedYesterday: false).missed, isEmpty);
      final behind = runOf(alternatingProgram, weekOne.take(4).toList());
      expect(_view(behind, 6, trainedYesterday: false).missed, isEmpty);
      expect(_view(behind, 5, trainedYesterday: false).missed, [
        '1/d5 on 5',
      ], reason: 'a day of the week that was missed still says so');
    });

    test('is free where a day of the week was moved, too', () {
      final moves = [
        DayMove(
          from: firstMonday.addDays(3),
          to: firstMonday.addDays(4),
          movedAt: firstMonday.at(9, 0),
        ),
      ];
      final friday = _view(
        runOf(alternatingProgram, weekOne.take(3).toList()),
        3,
        moves: moves,
      );
      expect(friday.today, ['1/d5']);
      expect(friday.next, ['1/d4 on 5']);
      final saturday = _view(
        runOf(alternatingProgram, weekOne),
        5,
        moves: moves,
      );
      expect(saturday.today, ['rest']);
    });

    test('gets no reminder', () {
      List<int> reminded(RunProgress progress, int on, {bool done = false}) => [
        for (final time in reminderTimes(
          now: firstMonday.addDays(on).at(9, 0),
          isPlanned: RunCalendar(
            progress,
            firstMonday.addDays(on),
            trainedToday: done,
          ).plannedDays().contains,
          startedToday: done,
        ))
          time.weekday,
      ];
      final friday = weekOne.take(4).toList();
      expect(reminded(runOf(alternatingProgram, friday), 4), [5, 1, 2, 3, 4]);
      expect(reminded(runOf(alternatingProgram, weekOne), 4, done: true), [
        1,
        2,
        3,
        4,
      ]);
      expect(reminded(runOf(alternatingProgram, weekOne), 7), [
        for (var weekday = 1; weekday <= 6; weekday++) weekday,
      ]);
      const plain = Program(id: 'p', name: 'Plain', days: []);
      expect(reminded(runOf(plain, const []), 0), isEmpty);
    });

    test('is no day to propose a change of, nor to plan', () {
      final saturday = firstMonday.addDays(5);
      for (final done in [weekOne.take(4).toList(), weekOne]) {
        final progress = runOf(alternatingProgram, done);
        expect(
          [
            for (final slot in programSlots(progress, const [], saturday, {}))
              slot.dayId,
          ],
          ['d1', 'd2', 'd3', 'd4', 'd5'],
        );
        expect([
          for (final each in programCandidates(progress, {}, today: saturday))
            if (each.weekday == 6) each.plan.dayId,
        ], isEmpty);
      }
    });
  });
}
