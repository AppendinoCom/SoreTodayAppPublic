import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/analysis/plan_week.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/plan/day_range.dart';
import 'package:soretoday/domain/plan/week_schedule.dart';

/// A program with a day for every letter of [schedule] but `-` and `r` (a
/// day of rest), planned in the weeks [weeks] gives it, else in all three.
Program _program(String schedule, {Map<String, List<int>> weeks = const {}}) =>
    Program.fromJson({
      'id': 'p',
      'name': 'P',
      'days': [
        for (final id in schedule.split('').toSet())
          if (id != '-')
            {
              'id': id,
              'name': id,
              'slots': [
                if (id != 'r')
                  {
                    'id': '$id.lift',
                    'exercise': 'lift',
                    'weeks': ?weeks[id],
                    'sets': [
                      {'reps': '5'},
                    ],
                  },
              ],
            },
      ],
      'weeks': [for (var week = 1; week <= 3; week++) <String, Object?>{}],
      'schedule': [
        for (final (index, id) in schedule.split('').indexed)
          {'weekday': index % 7 + 1, if (id != '-') 'day': id},
      ],
    });

String _of(Program program, int week) =>
    [for (final entry in scheduleOfWeek(program, week)) entry.dayId ?? '-']
        .join();

void main() {
  test('one week of a schedule is the schedule of every week', () {
    final program = _program(
      'a-b-c--',
      weeks: {
        'c': [2],
      },
    );
    expect(_of(program, 1), 'a-b-c--');
    expect(_of(program, 2), 'a-b-c--');
  });

  group('weeks that alternate between two splits', () {
    final program = _program(
      'ab-cd--efghij-',
      weeks: {
        for (final id in 'abcd'.split('')) id: [1, 3],
        for (final id in 'efghij'.split('')) id: [2],
      },
    );

    test('have the seven days with their own workouts', () {
      expect(_of(program, 1), 'ab-cd--');
      expect(_of(program, 2), 'efghij-');
      expect(_of(program, 3), 'ab-cd--');
    });

    test('train as many days as those have', () {
      expect(daysPerWeekOf(program), const DayRange(4, 6));
    });

    test('are weeks of seven days in the analysis', () {
      final odd = weekOfProgram(program, 1), even = weekOfProgram(program, 2);
      expect((odd.spanDays, odd.perWeek), (7, 1));
      expect([for (final day in odd.days) day.position], [0, 1, 3, 4]);
      expect((even.spanDays, even.perWeek), (7, 1));
      expect(even.days, hasLength(6));
    });
  });

  test('a rotation over two weeks is all of it in every week', () {
    final program = _program('a-b-c-a-b-c-a-');
    expect(_of(program, 1), 'a-b-c-a-b-c-a-');
    expect(daysPerWeekOf(program), const DayRange(4));
  });

  test('a week of rest in a rotation belongs to it', () {
    final program = _program('abc----------r');
    expect(_of(program, 1), hasLength(14));
    expect(weekOfProgram(program, 1).perWeek, 0.5);
  });

  test('a week with none of its days on the schedule has all of it', () {
    final program = _program(
      'ab-----cd-----',
      weeks: {
        for (final id in 'abcd'.split('')) id: [1],
      },
    );
    expect(_of(program, 2), 'ab-----cd-----');
  });
}
