import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/wellness/readiness_apply.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

/// The cases the API reads too (`fixtures/readiness-undo.json`).
void main() {
  final fixture = jsonDecode(
    File('../fixtures/readiness-undo.json').readAsStringSync(),
  ) as Map<String, Object?>;
  List<Slot> slotsOf(Object? json) => [
    for (final slot in json! as List<Object?>)
      Slot.fromJson(slot! as Map<String, Object?>),
  ];

  for (final item in fixture['cases']! as List<Object?>) {
    final each = item! as Map<String, Object?>;
    test(each['name']! as String, () {
      final free = each['free']! as bool;
      final patches = {
        for (final MapEntry(:key, :value)
            in (each['patches'] as Map<String, Object?>? ?? {}).entries)
          key: value! as Map<String, Object?>,
      };
      final day = Routine(id: 'd', name: 'D', slots: slotsOf(each['slots']));
      final undone = undoneReadiness(
        mark: WorkoutReadiness.fromJson(each['mark'])!,
        day: day,
        free: free,
        patches: patches,
      );
      if (free) {
        expect(
          [for (final slot in (undone.plan ?? day).slots) slot.toJson()],
          [for (final slot in slotsOf(each['then'])) slot.toJson()],
        );
      } else {
        expect(undone.patches ?? patches, each['then']);
      }
    });
  }

  test('only the sets it took out come back', () {
    for (final item in fixture['removed']! as List<Object?>) {
      final each = item! as Map<String, Object?>;
      List<int> of(String key) => (each[key]! as List<Object?>).cast<int>();
      expect(removedAfterUndo(of('now'), of('ours')), of('then'));
    }
  });
}
