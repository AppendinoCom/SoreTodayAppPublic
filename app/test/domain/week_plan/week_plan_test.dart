import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_plan/week_plan.dart';
import 'package:soretoday/domain/week_plan/workout_reminder.dart';

/// Monday 30 November to Sunday 6 December 2026; today is Thursday 3rd.
final _monday = CalendarDay(2026, 11, 30);
final _today = CalendarDay(2026, 12, 3);
const _plan = WeekPlan({1: 'push', 3: 'pull', 5: 'legs'});

DayMove _move(CalendarDay from, CalendarDay to, int minute) =>
    DayMove(from: from, to: to, movedAt: DateTime.utc(2026, 12, 3, 8, minute));

void main() {
  group('CalendarDay', () {
    test('a week runs Monday to Sunday across a month', () {
      final week = _today.week;
      expect(week.first, _monday);
      expect(week.last, CalendarDay(2026, 12, 6));
      expect(CalendarDay(2026, 12, 6).weekStart, _monday);
      expect(CalendarDay(2026, 12, 7).weekStart, CalendarDay(2026, 12, 7));
    });

    test('a week across the new year stays one week', () {
      final thursday = CalendarDay(2026, 1, 1);
      expect(thursday.weekStart, CalendarDay(2025, 12, 29));
      expect(thursday.isSameWeek(CalendarDay(2025, 12, 31)), isTrue);
      expect(thursday.isSameWeek(CalendarDay(2026, 1, 5)), isFalse);
    });

    test('adding days does not trip over a change of clocks', () {
      final beforeDst = CalendarDay(2026, 3, 28);
      expect(beforeDst.addDays(1), CalendarDay(2026, 3, 29));
      expect(beforeDst.addDays(2), CalendarDay(2026, 3, 30));
      expect(beforeDst.daysUntil(CalendarDay(2026, 4, 4)), 7);
    });

    test('reads and writes the day as ISO', () {
      expect(CalendarDay.parse('2026-12-05'), CalendarDay(2026, 12, 5));
      expect(CalendarDay(2026, 1, 9).toIso(), '2026-01-09');
      expect(() => CalendarDay.parse('5.12.2026'), throwsFormatException);
    });
  });

  group('WeekPlan', () {
    test('a weekday without a routine is a rest day', () {
      expect(_plan.routineOn(1), 'push');
      expect(_plan.routineOn(2), isNull);
      expect(_plan.trainingDays, 3);
    });

    test('a day can be given a routine or made a rest day', () {
      final changed = _plan.withDay(2, 'arms').withDay(1, null);
      expect(changed.routineByWeekday, {2: 'arms', 3: 'pull', 5: 'legs'});
    });

    test('a deleted routine leaves a rest day', () {
      expect(_plan.onlyRoutines({'push', 'legs'}).routineByWeekday, {
        1: 'push',
        5: 'legs',
      });
    });

    test('survives JSON and ignores what is not a weekday', () {
      expect(WeekPlan.fromJson(_plan.toJson()).routineByWeekday, {
        1: 'push',
        3: 'pull',
        5: 'legs',
      });
      expect(
        WeekPlan.fromJson({'0': 'x', '8': 'y', 'mon': 'z', '2': 3}).isEmpty,
        isTrue,
      );
    });
  });

  group('weekSchedule', () {
    test('without moves the week is the plan', () {
      final days = weekSchedule(_plan, const [], _today);
      expect(
        [for (final day in days) day.routineId],
        ['push', null, 'pull', null, 'legs', null, null],
      );
      expect(days.any((day) => day.isMoved), isFalse);
      expect(days.first.day, _monday);
    });

    test('a workout moved to a rest day leaves a rest day behind', () {
      final saturday = CalendarDay(2026, 12, 5);
      final days = weekSchedule(_plan, [
        _move(CalendarDay(2026, 12, 2), saturday, 0),
      ], _today);
      final wednesday = days[2], moved = days[5];
      expect((wednesday.routineId, wednesday.movedTo), (null, saturday));
      expect(moved.routineId, 'pull');
      expect(moved.movedFrom, CalendarDay(2026, 12, 2));
      expect(moved.isMoved, isTrue);
    });

    test('a workout moved onto a training day trades with it', () {
      final days = weekSchedule(_plan, [
        _move(_today.addDays(-1), _today.addDays(1), 0),
      ], _today);
      expect(days[2].routineId, 'legs');
      expect(days[4].routineId, 'pull');
      expect(days[2].movedFrom, CalendarDay(2026, 12, 4));
      expect(days[4].movedFrom, CalendarDay(2026, 12, 2));
    });

    test('moves apply in the order they were made', () {
      final days = weekSchedule(_plan, [
        // Made second, listed first.
        _move(CalendarDay(2026, 12, 3), CalendarDay(2026, 12, 6), 5),
        _move(CalendarDay(2026, 12, 2), CalendarDay(2026, 12, 3), 1),
      ], _today);
      expect(days[2].routineId, isNull);
      expect(days[3].routineId, isNull);
      expect(days[6].routineId, 'pull');
      expect(days[6].movedFrom, CalendarDay(2026, 12, 2));
      expect(days[2].movedTo, CalendarDay(2026, 12, 6));
    });

    test('moves of another week leave this one alone', () {
      final lastWeek = _move(
        CalendarDay(2026, 11, 23),
        CalendarDay(2026, 11, 24),
        0,
      );
      final days = weekSchedule(_plan, [lastWeek], _today);
      expect(days.any((day) => day.isMoved), isFalse);
      // The week it belonged to still shows it.
      final then = weekSchedule(_plan, [lastWeek], CalendarDay(2026, 11, 25));
      expect(then[1].routineId, 'push');
    });

    test('the change ends with the week', () {
      final move = _move(CalendarDay(2026, 12, 2), CalendarDay(2026, 12, 5), 0);
      expect(currentMoves([move], _today), [move]);
      expect(currentMoves([move], CalendarDay(2026, 12, 7)), isEmpty);
      final nextWeek = weekSchedule(_plan, [move], CalendarDay(2026, 12, 9));
      expect(nextWeek[2].routineId, 'pull');
    });

    test('plannedDayOf reads one day', () {
      expect(plannedDayOf(_plan, const [], _monday).routineId, 'push');
    });
  });

  group('canMove', () {
    test('within the week, onto today or later, not onto itself', () {
      final wednesday = CalendarDay(2026, 12, 2);
      expect(canMove(from: wednesday, to: _today, today: _today), isTrue);
      expect(
        canMove(from: _today, to: CalendarDay(2026, 12, 6), today: _today),
        isTrue,
      );
      expect(canMove(from: _today, to: wednesday, today: _today), isFalse);
      expect(canMove(from: _today, to: _today, today: _today), isFalse);
      expect(
        canMove(from: _today, to: CalendarDay(2026, 12, 7), today: _today),
        isFalse,
      );
    });
  });

  group('reminderTimes', () {
    final planned = weekPlanPlan(_plan, const []);

    test('reminds on planned days at the chosen time', () {
      final times = reminderTimes(
        now: DateTime(2026, 11, 30, 9),
        isPlanned: planned,
        startedToday: false,
        minutesOfDay: 18 * 60 + 30,
      );
      expect(times, [
        DateTime(2026, 11, 30, 18, 30),
        DateTime(2026, 12, 2, 18, 30),
        DateTime(2026, 12, 4, 18, 30),
      ]);
    });

    test('not today once a workout was started', () {
      final times = reminderTimes(
        now: DateTime(2026, 11, 30, 9),
        isPlanned: planned,
        startedToday: true,
      );
      expect(times.first, DateTime(2026, 12, 2, 18));
    });

    test('not today once the time has passed', () {
      final times = reminderTimes(
        now: DateTime(2026, 11, 30, 19),
        isPlanned: planned,
        startedToday: false,
      );
      expect(times.first, DateTime(2026, 12, 2, 18));
    });

    test('a moved workout moves its reminder', () {
      final moved = weekPlanPlan(_plan, [
        _move(CalendarDay(2026, 12, 2), CalendarDay(2026, 12, 3), 0),
      ]);
      final times = reminderTimes(
        now: DateTime(2026, 12, 1, 9),
        isPlanned: moved,
        startedToday: false,
      );
      expect(times.first, DateTime(2026, 12, 3, 18));
    });
  });
}
