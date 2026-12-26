import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';

void main() {
  group('PercentTarget', () {
    test('reads one number and a range, as a lifter types them', () {
      expect(PercentTarget.tryParse('75')?.label, '75');
      expect(PercentTarget.tryParse(' 75 % ')?.label, '75');
      expect(PercentTarget.tryParse('72,5')?.label, '72.5');
      expect(PercentTarget.tryParse('75-80')?.label, '75-80');
      expect(PercentTarget.tryParse('75 – 80%')?.label, '75-80');
      expect(PercentTarget.tryParse('75%-80%')?.label, '75-80');
      expect(PercentTarget.tryParse('110')?.label, '110');
    });

    test('a range is written low end first, and once when both are one', () {
      expect(PercentTarget.tryParse('80-75')?.label, '75-80');
      expect(PercentTarget.tryParse('75-75')?.label, '75');
      expect(PercentTarget.tryParse('75-75')?.isRange, isFalse);
    });

    test('nothing but positive numbers is one', () {
      for (final text in ['', '0', '0-75', '-5', 'heavy', '75-80-85', '7a']) {
        expect(PercentTarget.tryParse(text), isNull, reason: text);
      }
    });

    test('spans from the lowest to the highest', () {
      const targets = [
        PercentTarget(75, 80),
        PercentTarget(70, 70),
        PercentTarget(85, 85),
      ];
      expect(PercentTarget.spanning(targets)?.label, '70-85');
      expect(PercentTarget.spanning(const []), isNull);
    });
  });

  group('a planned set', () {
    test('keeps its percentage, next to a RIR', () {
      final set = PlannedSet.fromJson(const {
        'reps': '5',
        'rir': 2,
        'percent': '75-80',
      });
      expect(set.percent, const PercentTarget(75, 80));
      expect(set.rir, 2);
      expect(set.toJson(), {'reps': '5', 'rir': 2, 'percent': '75-80'});
    });

    test('of another client still opens', () {
      PercentTarget? of(Object? value) =>
          PlannedSet.fromJson({'percent': value}).percent;
      expect(of(75)?.label, '75');
      expect(of(72.5)?.label, '72.5');
      expect(of('heavy'), isNull);
      expect(of(null), isNull);
      expect(of(const ['75']), isNull);
      expect(PlannedSet.fromJson(const {}).toJson(), isEmpty);
    });
  });

  group('a slot', () {
    const json = {
      'id': 's',
      'exercise': 'pause-squat',
      'warmups': [
        {'reps': '5', 'percent': '50'},
      ],
      'sets': [
        {'x': 3, 'reps': '5', 'percent': '75'},
        {'reps': '3', 'percent': '80'},
      ],
      'percentOf': 'squat',
    };

    test('repeats the percentage with its set and writes it back so', () {
      final slot = Slot.fromJson(json);
      expect(
        [for (final set in slot.sets) set.percent?.label],
        ['50', '75', '75', '75', '80'],
      );
      expect(slot.toJson(), json);
    });

    test('counts from its own exercise unless it names another', () {
      expect(Slot.fromJson(json).maxExerciseId, 'squat');
      const plain = Slot(id: 's', exerciseId: 'bench', sets: []);
      expect(plain.maxExerciseId, 'bench');
      expect(plain.toJson().containsKey('percentOf'), isFalse);
    });

    test('only a weight can be a percentage', () {
      final slot = Slot.fromJson(json);
      expect(slot.usesPercent, isTrue);
      final timed = Slot.fromJson({...json, 'input': 'time'});
      expect(timed.usesPercent, isFalse);
    });
  });
}
