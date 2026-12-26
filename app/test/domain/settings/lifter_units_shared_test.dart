import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/effort_tracking.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/settings/effort_scale.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/workout_sheet/effort.dart';

/// The cases the web reads too (`fixtures/lifter-units.json`).
void main() {
  final shared = jsonDecode(
    File('../fixtures/lifter-units.json').readAsStringSync(),
  ) as Map<String, Object?>;
  Iterable<Map<String, Object?>> cases(String key) =>
      (shared[key]! as List<Object?>).cast<Map<String, Object?>>();

  test('a stored weight in the unit of the lifter', () {
    for (final c in cases('weights')) {
      final unit = WeightUnit.values.byName(c['unit']! as String);
      expect(unit.fromKg(c['stored']! as num), c['shown'], reason: '$c');
    }
    for (final c in cases('typedPounds')) {
      expect(
        WeightUnit.lb.toKg(c['typed']! as num),
        closeTo(c['stored']! as num, 0.00001),
      );
    }
  });

  test('effort on the scale of the lifter', () {
    EffortScale scale(Map<String, Object?> c) =>
        EffortScale.values.byName(c['scale']! as String);
    for (final c in cases('effort')) {
      expect(scale(c).show(c['stored']! as num), c['shown'], reason: '$c');
    }
    for (final c in cases('typedEffort')) {
      expect(scale(c).store(c['typed'] as num?), c['stored'], reason: '$c');
    }
  });

  test('whether effort is tracked and asked for', () {
    for (final c in cases('tracked')) {
      final own = EffortTracking.fromJson(c['own']);
      expect(
        tracksEffort(setting: c['setting']! as bool, own: own),
        c['tracked'],
        reason: '$c',
      );
    }
    for (final c in cases('asked')) {
      final sets = [
        for (final set in c['sets']! as List<Object?>)
          PlannedSet.fromJson(set! as Map<String, Object?>),
      ];
      expect(tracksRir(sets), c['asked'], reason: c['name']! as String);
    }
  });
}
