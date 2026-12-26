import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/body/measurement.dart';
import 'package:soretoday/domain/body_weight/body_weight.dart';
import 'package:soretoday/domain/health/health_body.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

HealthBodySample _s(
  String id,
  DateTime at,
  double value, {
  HealthBodyMetric metric = HealthBodyMetric.weight,
  bool own = false,
}) => HealthBodySample(
  sampleId: id,
  metric: metric,
  at: at,
  value: value,
  fromThisApp: own,
);

void main() {
  final dec5 = CalendarDay(2026, 12, 5);
  final dec6 = CalendarDay(2026, 12, 6);

  group('mapping', () {
    test('body fat: a fraction becomes percent, a percent stays', () {
      expect(bodyFatPercentOf(0.184), closeTo(18.4, 1e-9));
      expect(bodyFatPercentOf(18.4), 18.4);
    });

    test('implausible values are left out', () {
      expect(isPlausible(HealthBodyMetric.weight, 0.4), isFalse);
      expect(isPlausible(HealthBodyMetric.weight, 81), isTrue);
      expect(isPlausible(HealthBodyMetric.bodyFat, 0.9), isFalse);
      expect(isPlausible(HealthBodyMetric.bodyFat, 120), isFalse);
      expect(isPlausible(HealthBodyMetric.leanMass, double.nan), isFalse);
    });

    test('the first import reads everything, later ones overlap', () {
      expect(bodyImportFrom(null), firstBodyImport);
      final last = DateTime.utc(2026, 12, 8);
      expect(bodyImportFrom(last), last.subtract(bodyImportOverlap));
    });
  });

  group('import plan', () {
    test("keeps the store's samples, never the app's own", () {
      final plan = planBodyImport([
        _s('a', DateTime(2026, 12, 5, 7), 81),
        _s('own', DateTime(2026, 12, 5, 8), 80, own: true),
        _s('odd', DateTime(2026, 12, 5, 9), 0.3),
      ], storedInSpan: const {});
      expect(plan.keep.map((s) => s.sampleId), ['a']);
      expect(plan.remove, isEmpty);
    });

    test('a sample read again is the same sample: same id, saved once', () {
      final once = planBodyImport(
        [_s('a', DateTime(2026, 12, 5, 7), 81)],
        storedInSpan: {'a'},
      );
      expect(once.keep.map((s) => s.sampleId), ['a']);
      expect(once.remove, isEmpty);
    });

    test('a saved sample the store no longer has goes', () {
      final plan = planBodyImport(
        [_s('a', DateTime(2026, 12, 5, 7), 81)],
        storedInSpan: {'a', 'deleted'},
      );
      expect(plan.remove, {'deleted'});
    });
  });

  group('same day', () {
    test('the first reading of a day counts', () {
      final days = firstOfEachDay([
        _s('late', DateTime(2026, 12, 5, 21), 82),
        _s('early', DateTime(2026, 12, 5, 6, 30), 80.6),
        _s(
          'fat',
          DateTime(2026, 12, 5, 6),
          18,
          metric: HealthBodyMetric.bodyFat,
        ),
      ], HealthBodyMetric.weight);
      expect(days[dec5]!.sampleId, 'early');
      expect(days, hasLength(1));
    });
  });

  group('typed and imported', () {
    test('a typed weigh-in wins its day; other days come from the store', () {
      final merged = mergedWeighIns(
        [WeighIn(id: 'typed', day: dec5, kilograms: 80)],
        [
          _s('h5', DateTime(2026, 12, 5, 7), 81.5),
          _s('h6', DateTime(2026, 12, 6, 7), 80.456),
        ],
      );
      expect(merged.map((w) => (w.id, w.kilograms, w.isFromHealth)), [
        ('typed', 80, false),
        ('health:h6', 80.46, true),
      ]);
    });

    test('nothing typed and nothing read is nothing', () {
      expect(mergedWeighIns(const [], const []), isEmpty);
    });

    test('body fat: own measurements win, the store fills the rest', () {
      final merged = mergedBodyFat(
        [
          Measurement(
            id: 'm',
            day: dec5,
            kind: MeasurementKind.bodyFat,
            value: 17,
          ),
          Measurement(
            id: 'w',
            day: dec5,
            kind: MeasurementKind.waist,
            value: 80,
          ),
        ],
        [
          _s(
            'f5',
            DateTime(2026, 12, 5, 7),
            18.2,
            metric: HealthBodyMetric.bodyFat,
          ),
          _s(
            'f6',
            DateTime(2026, 12, 6, 7),
            18.04,
            metric: HealthBodyMetric.bodyFat,
          ),
        ],
      );
      expect(merged.map((v) => (v.day, v.value, v.fromHealth)), [
        (dec5, 17, false),
        (dec6, 18, true),
      ]);
    });

    test('lean mass comes only from the store', () {
      final lean = leanMassByDay([
        _s(
          'l',
          DateTime(2026, 12, 6, 7),
          64.123,
          metric: HealthBodyMetric.leanMass,
        ),
        _s('w', DateTime(2026, 12, 6, 7), 81),
      ]);
      expect(lean.map((v) => v.value), [64.12]);
    });

    test('fat mass only on days with both weight and body fat', () {
      final fat = fatMassByDay(
        [
          WeighIn(id: 'a', day: dec5, kilograms: 80),
          WeighIn(id: 'b', day: dec6, kilograms: 81),
        ],
        [BodyValue(dec5, 20, fromHealth: true)],
      );
      expect(fat.map((v) => (v.day, v.value)), [(dec5, 16)]);
    });
  });
}
