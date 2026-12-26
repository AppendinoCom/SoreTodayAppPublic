import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/program_resolver.dart';

const _warmup = PlannedSet(type: SetType.warmup, reps: RepTarget.range(8, 10));
const _working = PlannedSet(reps: RepTarget.range(6, 8), rir: 0);
const _drop = PlannedSet(type: SetType.drop, weightChange: '-25%');

void main() {
  group('RepTarget', () {
    test('parses a count, a range and free text', () {
      expect(RepTarget.parse('8').min, 8);
      expect(RepTarget.parse('8').max, 8);
      expect(RepTarget.parse('8-10').label, '8-10');
      expect(RepTarget.parse('AMRAP').isNumeric, isFalse);
      expect(RepTarget.parse('4, 6, 8').label, '4, 6, 8');
    });

    test('keeps a reversed range as text instead of guessing', () {
      expect(RepTarget.parse('10-8').text, '10-8');
    });
  });

  group('Slot file form', () {
    test('groups sets by kind and collapses identical runs', () {
      const slot = Slot(
        id: 's',
        exerciseId: 'e',
        sets: [_warmup, _warmup, _working, _working, _working, _drop],
      );
      final json = slot.toJson();
      expect(json['warmups'], [
        {'x': 2, 'reps': '8-10'},
      ]);
      expect(json['sets'], [
        {'x': 3, 'reps': '6-8', 'rir': 0},
      ]);
      expect(json['extensions'], [
        {'type': 'drop', 'weightChange': '-25%'},
      ]);
      expect(Slot.fromJson(json).toJson(), json);
      expect(Slot.fromJson(json).sets, hasLength(6));
    });

    test('keeps an unusual set order by writing every type', () {
      const slot = Slot(
        id: 's',
        exerciseId: 'e',
        sets: [_working, _warmup, _working],
      );
      final json = slot.toJson();
      expect(json.containsKey('warmups'), isFalse);
      expect(
        [for (final set in Slot.fromJson(json).sets) set.type],
        [SetType.working, SetType.warmup, SetType.working],
      );
    });
  });

  group('resolveProgramDay', () {
    const program = Program(
      id: 'p',
      name: 'P',
      days: [
        Routine(
          id: 'd1',
          name: 'Upper',
          slots: [
            Slot(id: 'a', exerciseId: 'press', sets: [_warmup, _working]),
            Slot(id: 'b', exerciseId: 'row', sets: [_working], onlyWeeks: [2]),
            Slot(id: 'c', exerciseId: 'curl', techniqueId: 'drop'),
          ],
        ),
      ],
      weeks: [
        ProgramWeek(label: 'Intro'),
        ProgramWeek(
          dayNames: {'d1': 'Upper (deload)'},
          order: {
            'd1': ['c', 'a', 'b'],
          },
          patches: {
            'a': {
              'sets': [
                {'reps': '6-8', 'rir': 3},
              ],
            },
            'c': {'technique': null, 'note': 'easy'},
          },
        ),
      ],
    );

    test('week without changes gives the base day', () {
      final day = resolveProgramDay(program, 1, 'd1');
      expect(day.name, 'Upper');
      expect([for (final slot in day.slots) slot.id], ['a', 'c']);
      expect(day.slots.first.sets.last.rir, 0);
    });

    test('week patches change only the fields they name', () {
      final day = resolveProgramDay(program, 2, 'd1');
      expect(day.name, 'Upper (deload)');
      expect([for (final slot in day.slots) slot.id], ['c', 'a', 'b']);
      final press = day.slots[1];
      expect(press.sets.first.type, SetType.warmup);
      expect(press.sets.last.rir, 3);
      expect(day.slots.first.techniqueId, isNull);
      expect(day.slots.first.note, 'easy');
    });

    test('week past the end of the program gives the base day', () {
      expect(resolveProgramDay(program, 9, 'd1').slots, hasLength(2));
    });
  });
}
