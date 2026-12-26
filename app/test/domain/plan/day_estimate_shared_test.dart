import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/plan/day_estimate.dart';

/// The cases the API's estimate is held to as well
/// (`api/src/features/stats/day-estimate.shared.test.ts`).
void main() {
  final fixture = jsonDecode(
    File('../fixtures/day-estimate.json').readAsStringSync(),
  ) as Map<String, Object?>;
  for (final entry
      in (fixture['cases']! as List<Object?>).cast<Map<String, Object?>>()) {
    test(entry['name']! as String, () {
      final day = Routine(
        id: 'd',
        name: 'Day',
        slots: [
          for (final slot in entry['slots']! as List<Object?>)
            Slot.fromJson(slot! as Map<String, Object?>),
        ],
      );
      expect(estimateDayMinutes(day), entry['minutes']);
      expect(countWorkSets(day), entry['sets']);
    });
  }
}
