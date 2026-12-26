import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/readiness_apply.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

import '../../support/shared_answers.dart';
import '../../support/shared_sheets.dart';

/// The cases the API reads too (`fixtures/readiness-apply.json`).
void main() {
  final shared = sharedFixture('readiness-apply');
  testSharedCases('readiness-apply', shared, (json) {
    final day = Routine(
      id: 'd',
      name: 'D',
      slots: [
        for (final slot in json['slots']! as List<Object?>)
          Slot.fromJson(slot! as Map<String, Object?>),
      ],
    );
    final free = json['free']! as bool;
    final patches = {
      for (final MapEntry(:key, :value)
          in (json['patches'] as Map<String, Object?>? ?? {}).entries)
        key: value! as Map<String, Object?>,
    };
    final applied = applyReadiness(
      level: ReadinessEase.values.byName(json['level']! as String),
      day: day,
      free: free,
      patches: patches,
      band: switch (json['band']) {
        final String band => ReadinessBand.values.byName(band),
        _ => null,
      },
      score: json['score'] as int?,
      cardioOnly: json['cardioOnly']! as bool,
    );
    return {
      'mark': applied.mark.toJson(),
      'removed': {
        for (final MapEntry(:key, :value) in applied.removals.entries)
          key: value.removed,
      },
      if (free)
        'slots': [for (final slot in (applied.plan ?? day).slots) slot.toJson()]
      else
        'patches': applied.patches ?? patches,
    };
  });
}
