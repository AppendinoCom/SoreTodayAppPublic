import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/progression/estimated_max.dart';
import 'package:soretoday/domain/settings/weight_step.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/tips/weight_grid.dart';

/// The cases the web's 1RM calculator reads too (`fixtures/load-table.json`):
/// the app is the reference. They are in the lifter's unit.
void main() {
  final fixture = (jsonDecode(
    File('../fixtures/load-table.json').readAsStringSync(),
  ) as Map).cast<String, Object?>();

  for (final entry in fixture['cases']! as List) {
    final json = (entry as Map).cast<String, Object?>();
    test(json['name']! as String, () {
      final unit = WeightUnit.values.byName(json['unit']! as String);
      final grid = WeightGrid(
        unit,
        choice: SuggestedWeightStep.values.byName(json['step']! as String),
      );
      final max = oneRepMaxOf(
        unit.toKg(json['weight']! as num),
        json['reps']! as int,
      );
      final expected = json['oneRepMax'] as num?;
      if (expected == null) {
        expect(max, isNull);
        return;
      }
      expect(max, closeTo(unit.toKg(expected), 0.006));
      final loads = loadTable(max!, grid);
      expect(
        [for (final load in loads) load.weight],
        [
          for (final weight in json['loads']! as List)
            closeTo(unit.toKg(weight as num), 0.006),
        ],
      );
      expect(
        [for (final load in loads) load.reps],
        [for (var reps = 1; reps <= 12; reps++) reps],
      );
    });
  }
}
