import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/bands/band_role_of.dart';
import 'package:soretoday/domain/bands/band_scale.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';

typedef Json = Map<String, dynamic>;

/// The bands a set is picked from at the gym trained at. The API does it
/// too (`gym-bands.shared.test.ts`), over the shared cases of
/// `fixtures/gym-bands.json`.
void main() {
  final fixture =
      jsonDecode(File('../fixtures/gym-bands.json').readAsStringSync()) as Json;
  for (final entry in (fixture['cases'] as List).cast<Json>()) {
    test(entry['name'] as String, () {
      final json = entry['exercise'] as Json;
      final exercise = Exercise(
        id: 'x',
        name: json['name'] as String,
        equipment: (json['equipment'] as List).cast<String>(),
      );
      final weights = entry['weights'] as Json?;
      final slot = withGymBands(
        Routine(
          id: 'r',
          name: 'R',
          slots: [Slot.fromJson(entry['slot'] as Json)],
        ),
        roleOf: (_) => defaultBandRoleOf(exercise),
        weights: weights == null ? null : GymWeights.fromJson(weights),
      ).slots.single;
      final values = slot.inputMode == SetInputMode.choice
          ? [
              for (final value in slot.choices!.values)
                {
                  'label': value.label,
                  'color': value.color,
                  'aka': value.formerLabels,
                },
            ]
          : null;
      expect(values, entry['choices']);
    });
  }
}
