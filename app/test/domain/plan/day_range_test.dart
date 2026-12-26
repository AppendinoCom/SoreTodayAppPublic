import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/builtin/built_in_program.dart';
import 'package:soretoday/domain/builtin/program_categories.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/plan/day_range.dart';

import '../../support/uneven_program.dart';

Program _split({required List<String> schedule, List<Object?>? weeks}) =>
    Program.fromJson({
      'id': 'split',
      'name': 'Split',
      'days': [
        for (final id in ['a', 'b', 'c'])
          {
            'id': id,
            'name': id,
            'slots': [
              {'id': '$id.1', 'exercise': 'lift', 'sets': <Object?>[]},
            ],
          },
        {'id': 'rest', 'name': 'Rest', 'slots': <Object?>[]},
      ],
      'weeks': ?weeks,
      'schedule': [
        for (final (index, day) in schedule.indexed)
          {'weekday': index % 7 + 1, if (day != '-') 'day': day},
      ],
    });

void main() {
  test('weeks of a different number of days make a range', () {
    expect(daysPerWeekOf(alternatingProgram), const DayRange(5, 6));
    expect(trainingDaysOf(alternatingProgram), const DayRange(5, 6));
    expect(daysPerWeekOf(shrinkingProgram), const DayRange(2, 4));
  });

  test('a deload week and a test of the maxima are no usual weeks', () {
    DayRange of(List<Map<String, Object?>> weeks) => daysPerWeekOf(
      Program.fromJson({...shrinkingProgram.toJson(), 'weeks': weeks}),
    );
    // Weeks 1 and 2 have four days, weeks 3 and 4 two.
    expect(
      of([
        {'label': 'Block 1'},
        {'label': 'Block 1'},
        {'label': 'Taper Week', 'kind': 'deload'},
        {'label': 'Max Testing Week'},
      ]),
      const DayRange(4),
    );
    expect(
      of([
        for (var week = 1; week <= 4; week++) {'label': 'Deload'},
      ]),
      const DayRange(2, 4),
    );
    expect(isTestWeekLabel('Greatest Week'), isFalse);
  });

  test('without weeks or a schedule the days of the cycle count', () {
    expect(daysPerWeekOf(_split(schedule: const [])), const DayRange(3));
    expect(trainingDaysOf(_split(schedule: const [])), const DayRange(3));
    expect(trainingDaysOf(const Program(id: 'p', name: 'P')).most, 0);
  });

  test('a schedule counts per seven days, its days of rest not at all', () {
    final once = _split(schedule: ['a', '-', 'b', 'rest', 'c', '-', '-']);
    expect(daysPerWeekOf(once), const DayRange(3));
    final overTwo = _split(schedule: [...'a-b-c-a-b-c-a-'.split('')]);
    expect(overTwo.schedule, hasLength(14));
    expect(daysPerWeekOf(overTwo), const DayRange(4));
  });

  group('a cycle longer than a week, its days of rest among its days', () {
    Program tenDays({List<String> schedule = const [], List<Object?>? weeks}) =>
        Program.fromJson({
          'id': 'ten',
          'name': 'Ten',
          'days': [
            for (var number = 1; number <= 10; number++)
              {
                'id': 'd$number',
                'name': 'Day $number',
                if (number % 5 != 0)
                  'slots': [
                    {'id': 'd$number.1', 'exercise': 'x', 'sets': <Object?>[]},
                  ],
              },
          ],
          'weeks': weeks ?? [<String, Object?>{}, <String, Object?>{}],
          'schedule': [
            for (final (index, day) in schedule.indexed)
              {'weekday': index % 7 + 1, if (day != '-') 'day': day},
          ],
        });
    final overTwoWeeks = 'd1 d2 - d3 d4 - - d6 d7 - d8 d9 - -'.split(' ');

    test('takes its own number of days', () {
      expect(cycleDaysOf(tenDays()), 10);
      expect(cycleDaysOf(_split(schedule: const [])), isNull);
      expect(cycleDaysOf(alternatingProgram), isNull);
    });

    test('trains as often as the schedule says, or as the cycle does', () {
      final spread = tenDays(schedule: overTwoWeeks);
      expect(daysPerWeekOf(spread), const DayRange(4, 6));
      expect(daysPerWeekOf(tenDays()), const DayRange(6));
      expect(trainingDaysOf(spread), const DayRange(8));
    });

    test('is none where a week leaves some of its days out', () {
      final byWeek = tenDays().toJson();
      ((byWeek['days']! as List).first as Map)['slots'] = [
        {
          'id': 'd1.1',
          'exercise': 'x',
          'sets': <Object?>[],
          'weeks': [2],
        },
      ];
      expect(cycleDaysOf(Program.fromJson(byWeek)), isNull);
    });
  });

  test('the index has the range, and an index of one number still reads', () {
    BuiltInProgram entry(Program program) => builtInEntryOf(
      program,
      file: 'p.json',
      collection: 'c',
      categories: const ProgramCategories(),
    );
    final json = entry(alternatingProgram).toJson();
    expect((json['daysPerWeek'], json['daysPerWeekMost']), (5, 6));
    expect(
      BuiltInProgram.fromJson(json, collection: 'c').daysPerWeek,
      const DayRange(5, 6),
    );
    final even = entry(_split(schedule: const [])).toJson();
    expect(even['daysPerWeek'], 3);
    expect(even.containsKey('daysPerWeekMost'), isFalse);
    expect(
      BuiltInProgram.fromJson(even, collection: 'c').daysPerWeek,
      const DayRange(3),
    );
  });
}
