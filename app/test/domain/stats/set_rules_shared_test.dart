import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/muscle_volume.dart';
import 'package:soretoday/domain/stats/one_rep_max.dart';
import 'package:soretoday/domain/stats/training_sets.dart';

/// The cases the API's set rules test reads too (`fixtures/set-rules.json`):
/// the app is the reference.
final _cases =
    (jsonDecode(File('../fixtures/set-rules.json').readAsStringSync())
            as Map<String, Object?>)['cases']!
        as List;

double? _rounded(double? value) =>
    value == null ? null : (value * 100).roundToDouble() / 100;

void main() {
  for (final testCase in _cases) {
    final json = (testCase as Map).cast<String, Object?>();
    test(json['name']! as String, () {
      final fields = (json['set']! as Map).cast<String, Object?>();
      final set = LoggedSet(
        type: SetType.values.byName(fields['type']! as String),
        index: 0,
        loggedAt: DateTime.utc(2026, 3, 4, 12),
        weight: fields['weight'] as num?,
        weightText: fields['weightText'] as String?,
        reps: fields['reps'] as int?,
        seconds: fields['seconds'] as int?,
        meters: fields['meters'] as num?,
      );
      expect(isWorkSet(set), json['workSet']);
      expect(setCredit(set), (json['credit']! as num).toDouble());
      expect(setVolume(set), (json['volume']! as num).toDouble());
      expect(
        _rounded(estimateOneRepMax(set.weight, set.reps)),
        (json['oneRepMax'] as num?)?.toDouble(),
      );
    });
  }
}
