import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/body/measurement.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

Measurement _m(String id, int day, MeasurementKind kind, double value) =>
    Measurement(
      id: id,
      day: CalendarDay(2026, 12, day),
      kind: kind,
      value: value,
    );

void main() {
  test('lengths follow the weight unit: centimetres or inches', () {
    expect(LengthUnit.of(WeightUnit.kg), LengthUnit.cm);
    expect(LengthUnit.of(WeightUnit.lb), LengthUnit.inch);
    expect(LengthUnit.inch.fromCm(2.54), 1);
    expect(LengthUnit.inch.fromCm(84), 33.1);
    expect(LengthUnit.inch.toCm(10), closeTo(25.4, 1e-9));
    expect(shownValue(MeasurementKind.waist, WeightUnit.lb, 84), 33.1);
    expect(shownValue(MeasurementKind.waist, WeightUnit.kg, 84.04), 84.0);
  });

  test('body fat stays in percent whatever the unit', () {
    expect(shownValue(MeasurementKind.bodyFat, WeightUnit.lb, 18.25), 18.3);
    expect(
      parseMeasurement('18,5', MeasurementKind.bodyFat, WeightUnit.lb),
      18.5,
    );
  });

  test('typed values are read in the unit and checked for sense', () {
    expect(
      parseMeasurement('33', MeasurementKind.waist, WeightUnit.lb),
      closeTo(83.82, 1e-9),
    );
    expect(
      parseMeasurement(' 84,5 ', MeasurementKind.waist, WeightUnit.kg),
      84.5,
    );
    expect(parseMeasurement('', MeasurementKind.waist, WeightUnit.kg), isNull);
    expect(
      parseMeasurement('abc', MeasurementKind.neck, WeightUnit.kg),
      isNull,
    );
    expect(
      parseMeasurement('400', MeasurementKind.chest, WeightUnit.kg),
      isNull,
    );
    expect(
      parseMeasurement('80', MeasurementKind.bodyFat, WeightUnit.kg),
      isNull,
    );
    expect(parseMeasurement('0', MeasurementKind.neck, WeightUnit.kg), isNull);
  });

  test('the latest of each kind, in the order of the kinds', () {
    final all = [
      _m('a', 1, MeasurementKind.waist, 85),
      _m('b', 3, MeasurementKind.waist, 84),
      _m('c', 2, MeasurementKind.bodyFat, 18),
    ];
    final latest = latestByKind(all);
    expect(latest.keys, [MeasurementKind.bodyFat, MeasurementKind.waist]);
    expect(latest[MeasurementKind.waist]!.id, 'b');
    expect(latestChange(all, MeasurementKind.waist), -1);
    expect(latestChange(all, MeasurementKind.bodyFat), isNull);
    expect(historyOf(all.reversed, MeasurementKind.waist).map((m) => m.id), [
      'a',
      'b',
    ]);
  });

  test('JSON round trip; a kind this app does not know is left out', () {
    final m = _m('a', 5, MeasurementKind.calfLeft, 38.5);
    final back = Measurement.fromJson(m.toJson())!;
    expect(back.toJson(), {
      'id': 'a',
      'day': '2026-12-05',
      'kind': 'calf_left',
      'value': 38.5,
    });
    expect(
      Measurement.fromJson({
        'id': 'x',
        'day': '2026-12-05',
        'kind': 'wrist_left',
        'value': 17,
      }),
      isNull,
    );
    expect(MeasurementKind.values.map((k) => k.wire).toSet(), hasLength(14));
  });
}
