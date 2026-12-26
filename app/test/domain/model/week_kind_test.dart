import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/plan/edit/program_edit.dart';
import 'package:soretoday/domain/program_file.dart';
import 'package:soretoday/domain/run/week_kinds.dart';

Program _program(List<Map<String, Object?>> weeks) => Program.fromJson({
  'id': 'p',
  'name': 'P',
  'days': [
    {'id': 'd1', 'name': 'Day', 'slots': <Object?>[]},
  ],
  'weeks': weeks,
});

void main() {
  group('the label suggests a kind', () {
    test('intro, deload and everything else', () {
      expect(weekKindOfLabel('Intro Week'), WeekKind.intro);
      expect(weekKindOfLabel('intro'), WeekKind.intro);
      expect(weekKindOfLabel('Block 2 - Deload Week'), WeekKind.deload);
      expect(
        weekKindOfLabel('SEMI-DELOAD WEEK: AVOID FAILURE'),
        WeekKind.deload,
      );
      expect(weekKindOfLabel('Block 1'), WeekKind.normal);
      expect(
        weekKindOfLabel('Introduction and Strength Base'),
        WeekKind.normal,
      );
      expect(weekKindOfLabel(null), WeekKind.normal);
    });
  });

  group('ProgramWeek kind in JSON', () {
    test('an old week without kind reads it from its label, and is '
        'written back without one', () {
      final program = _program([
        {'label': 'Intro Week'},
        {'label': 'Block 1'},
        {'label': 'Block 2 - Deload Week'},
      ]);

      expect(
        [for (final w in program.weeks) w.kind],
        [WeekKind.intro, WeekKind.normal, WeekKind.deload],
      );
      expect([for (final w in program.weeks) w.chosenKind], [null, null, null]);
      final json = program.toJson()['weeks']! as List<Object?>;
      expect([for (final w in json) (w! as Map)['kind']], [null, null, null]);
    });

    test('a chosen kind wins over the label and survives a round trip', () {
      var program = _program([
        {'label': 'Block 1'},
        {'label': 'Block 2 - Deload Week'},
        {},
      ]);
      program = withWeekKind(program, 1, WeekKind.intro);
      program = withWeekKind(program, 2, WeekKind.normal);
      program = withWeekKind(program, 3, WeekKind.deload);

      final back = decodeProgramFile(encodeProgramFile(program));

      expect(
        [for (final w in back.weeks) w.kind],
        [WeekKind.intro, WeekKind.normal, WeekKind.deload],
      );
      expect(back.weeks[1].label, 'Block 2 - Deload Week');
      final json = back.toJson()['weeks']! as List<Object?>;
      expect(
        [for (final w in json) (w! as Map)['kind']],
        ['intro', 'normal', 'deload'],
      );
    });

    test('a normal week with a normal label stays without kind', () {
      final program = withWeekKind(
        _program([
          {'label': 'Block 1'},
        ]),
        1,
        WeekKind.normal,
      );
      expect((program.toJson()['weeks']! as List).single, {'label': 'Block 1'});
    });

    test('an unknown kind from a newer client reads as not chosen', () {
      final program = _program([
        {'label': 'Deload', 'kind': 'taper'},
      ]);
      expect(program.weeks.single.chosenKind, isNull);
      expect(program.weeks.single.kind, WeekKind.deload);
    });
  });

  group('WeekKinds', () {
    final kinds = WeekKinds.of([
      _program([
        {'label': 'Intro Week'},
        {},
        {'kind': 'deload'},
      ]),
    ]);
    ProgramPosition at(String program, int week) => ProgramPosition(
      programId: program,
      cycle: 2,
      weekNumber: week,
      dayId: 'd1',
    );

    test('tells the week of a workout, in any cycle', () {
      expect(kinds.of(at('p', 1)), WeekKind.intro);
      expect(kinds.of(at('p', 2)), WeekKind.normal);
      expect(kinds.of(at('p', 3)), WeekKind.deload);
    });

    test('is normal outside a program and for an unknown one', () {
      expect(kinds.of(null), WeekKind.normal);
      expect(kinds.of(at('gone', 1)), WeekKind.normal);
      expect(kinds.of(at('p', 9)), WeekKind.normal);
    });
  });
}
