import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/recovery/recovery.dart';
import 'package:soretoday/domain/recovery/recovery_summary.dart';
import 'package:soretoday/domain/today/week_strip.dart';

import '../cardio/shared_cases.dart';
import '../stats/progress_cases.dart';

/// The cases the API's progress test reads too
/// (`fixtures/muscle-recovery.json`): the app is the reference.
void main() {
  final shared = sharedFile('muscle-recovery');
  final exercises = exercisesOf(shared);
  final now = DateTime.parse(shared['now']! as String);

  for (final json in casesOf(shared, 'cases')) {
    test(json['name']! as String, () {
      final state = recoveryOf(
        workoutsOf(json),
        exercises: exercises,
        now: now,
      );
      final expected = json['expected']! as Json;
      final tired = {
        for (final muscle in state.muscles)
          if (muscle.freshness < 1) muscle.muscle: muscle,
      };
      expect(tired.keys.toSet(), expected.keys.toSet());
      for (final MapEntry(key: name, :value) in expected.entries) {
        final muscle = tired[name]!, wanted = value! as Json;
        expect(
          muscle.freshness,
          closeTo(wanted['freshness']! as num, 1e-9),
          reason: name,
        );
        expect(muscle.freshness >= readyFreshness, wanted['isReady']);
        expect(
          muscle.readyAt?.toUtc(),
          DateTime.parse(wanted['readyAt']! as String),
          reason: name,
        );
      }
      final parts = [for (final p in json['parts']! as List) p as Json];
      for (final (i, part) in partRecovery(state).indexed) {
        expect(part.part.name, parts[i]['part']);
        expect(part.freshness, closeTo(parts[i]['freshness']! as num, 1e-9));
        final readyAt = parts[i]['readyAt'] as String?;
        expect(
          part.readyAt?.toUtc(),
          readyAt == null ? null : DateTime.parse(readyAt),
          reason: part.part.name,
        );
      }
    });
  }
}
