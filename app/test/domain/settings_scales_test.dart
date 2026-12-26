import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/settings/distance_unit.dart';
import 'package:soretoday/domain/settings/effort_scale.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';

void main() {
  group('effort scale', () {
    test('RIR shows and stores as it is', () {
      expect(EffortScale.rir.show(2), 2);
      expect(EffortScale.rir.store(1.5), 1.5);
      expect(EffortScale.rir.range(1, 2), (1, 2));
    });

    test('RPE is ten minus RIR, half steps included', () {
      expect(EffortScale.rpe.show(2), 8);
      expect(EffortScale.rpe.show(0), 10);
      expect(EffortScale.rpe.show(1.5), 8.5);
      expect(EffortScale.rpe.show(1.5), isA<double>());
      expect(EffortScale.rpe.show(2), isA<int>());
      expect(EffortScale.rpe.store(8), 2);
      expect(EffortScale.rpe.store(9.5), 0.5);
      expect(EffortScale.rpe.store(null), isNull);
    });

    test('a range turns round: RIR 1-2 is RPE 8-9', () {
      expect(EffortScale.rpe.range(1, 2), (8, 9));
      expect(EffortScale.rpe.range(0, 0), (10, 10));
    });

    test('nothing goes under RIR 0, low RPE is kept', () {
      expect(EffortScale.rpe.store(11), 0);
      expect(EffortScale.rir.store(-1), 0);
      expect(EffortScale.rpe.store(3), 7);
    });

    test('no noise of the subtraction, no decimals on a whole number', () {
      expect(EffortScale.rpe.store(9.3), 0.7);
      expect(EffortScale.rpe.show(1.7), 8.3);
      expect(EffortScale.rpe.show(2.0), isA<int>());
      expect(EffortScale.rir.store(2.0), isA<int>());
      expect(EffortScale.rir.store(null), isNull);
    });

    test('a value survives the way there and back', () {
      for (final rir in [0, 0.5, 1, 2.5, 4]) {
        expect(EffortScale.rpe.store(EffortScale.rpe.show(rir)), rir);
      }
    });
  });

  group('distance unit', () {
    test('follows the weight unit by default', () {
      expect(DistanceUnit.defaultFor(WeightUnit.kg), DistanceUnit.km);
      expect(DistanceUnit.defaultFor(WeightUnit.lb), DistanceUnit.mi);
    });

    test('converts to metres and back', () {
      expect(DistanceUnit.km.toMeters(5.2), 5200);
      expect(DistanceUnit.km.fromMeters(2500), 2.5);
      expect(DistanceUnit.mi.toMeters(1), 1609.34);
      expect(DistanceUnit.mi.fromMeters(1609.344), closeTo(1, 1e-9));
    });
  });
}
