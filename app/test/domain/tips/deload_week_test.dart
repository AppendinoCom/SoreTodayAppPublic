import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/plan/edit/program_edit.dart';
import 'package:soretoday/domain/tips/deload_week.dart';

/// A day with one slot whose working sets aim for [rirs], week by week:
/// an intro week at RIR 3, two harder weeks and a deload at RIR 4.
Program _program({String? lastLabel}) => Program.fromJson({
  'id': 'p',
  'name': 'P',
  'days': [
    {
      'id': 'd1',
      'name': 'Day',
      'slots': [
        {
          'id': 'd1.press',
          'exercise': 'press',
          'warmups': [
            {'reps': '8', 'rir': 6},
          ],
          'sets': [
            {'x': 2, 'reps': '8-10', 'rir': 3},
          ],
        },
      ],
    },
  ],
  'weeks': [
    {'label': 'Intro'},
    for (final rir in [2, 1])
      {
        'patches': {
          'd1.press': {
            'sets': [
              {'x': 2, 'reps': '8-10', 'rir': rir},
            ],
          },
        },
      },
    {
      'label': ?lastLabel,
      'patches': {
        'd1.press': {
          'sets': [
            {'x': 2, 'reps': '8-10', 'rir': 4},
          ],
        },
      },
    },
  ],
});

WeekEffort _week(Program program, int week, {String slotId = 'd1.press'}) =>
    weekEffortOf(program, weekNumber: week, dayId: 'd1', slotId: slotId);

void main() {
  test('the first week of a program is no deload, however light', () {
    final week = _week(_program(), 1);
    expect(week.previousRir, isNull);
    expect(isDeloadWeek(3, week), isFalse);
  });

  test('a week harder than the one before is no deload', () {
    expect(_week(_program(), 2).previousRir, 3);
    expect(isDeloadWeek(2, _week(_program(), 2)), isFalse);
  });

  test('a light week easier than the one before is a deload', () {
    final week = _week(_program(), 4);
    expect(week.previousRir, 1);
    expect(isDeloadWeek(4, week), isTrue);
  });

  test('an easier week that is still hard is no deload', () {
    expect(isDeloadWeek(2, const WeekEffort(previousRir: 0)), isFalse);
  });

  test('a week the program names a deload is one from its label', () {
    final named = _week(_program(lastLabel: 'Block 2 - Deload Week'), 4);
    expect(named.kind, WeekKind.deload);
    expect(named.isKindSet, isTrue);
    expect(isDeloadWeek(3, named), isTrue);
    expect(_week(_program(), 1).kind, WeekKind.intro);
  });

  test('a week marked a deload is one whatever its target', () {
    const marked = WeekEffort(kind: WeekKind.deload, isKindSet: true);
    expect(isDeloadWeek(1, marked), isTrue);
    expect(isDeloadWeek(0, marked), isTrue);
  });

  test('a week marked normal or intro is never guessed a deload', () {
    const normal = WeekEffort(previousRir: 1, isKindSet: true);
    expect(isDeloadWeek(4, normal), isFalse);
    const intro = WeekEffort(
      previousRir: 1,
      kind: WeekKind.intro,
      isKindSet: true,
    );
    expect(isDeloadWeek(4, intro), isFalse);
  });

  test('a deload chosen as normal turns the label guess off', () {
    final program = _program(lastLabel: 'Block 2 - Deload Week');
    final normal = Program.fromJson(
      withWeekKind(program, 4, WeekKind.normal).toJson(),
    );
    final week = _week(normal, 4);
    expect(week.kind, WeekKind.normal);
    expect(isDeloadWeek(4, week), isFalse);
  });

  test('looksLikeDeload hints at a lighter week whose kind is not set', () {
    expect(looksLikeDeload(_program(), 4), isTrue);
    expect(looksLikeDeload(_program(), 2), isFalse);
    expect(looksLikeDeload(_program(), 1), isFalse);
    expect(
      looksLikeDeload(_program(lastLabel: 'Block 2 - Deload Week'), 4),
      isFalse,
    );
  });

  test('a slot that was not in the week before has nothing to compare', () {
    expect(_week(_program(), 4, slotId: 'd1.other').previousRir, isNull);
  });

  test('only working sets count, and only those with a RIR', () {
    expect(
      highestWorkingRir(const [
        PlannedSet(type: SetType.warmup, rir: 6),
        PlannedSet(rir: 1),
        PlannedSet(),
        PlannedSet(rir: 2),
      ]),
      2,
    );
    expect(highestWorkingRir(const [PlannedSet()]), isNull);
  });
}
