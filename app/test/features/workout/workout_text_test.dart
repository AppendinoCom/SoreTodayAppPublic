import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/plan/set_runs.dart';
import 'package:soretoday/features/program/plan_text.dart';
import 'package:soretoday/features/workout/workout_text.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  test('a set says its reps, effort and hold in a few words', () {
    expect(
      targetLabel(l10n, const PlannedSet(reps: RepTarget.range(6, 8), rir: 0)),
      '6-8 · RIR 0',
    );
    expect(
      targetLabel(l10n, const PlannedSet(type: SetType.hold, holdSeconds: 30)),
      '30 s',
    );
  });

  test('a first warm-up is done with the empty bar', () {
    // As it is stored and synced, next to `light` and `heavy`.
    final bar = PlannedSet.fromJson(const {
      'type': 'warmup',
      'reps': '15',
      'intensity': 'empty bar',
    });
    expect(targetLabel(l10n, bar), '15 · empty bar');
    expect(describeSetRun(l10n, SetRun(bar, 1)), '1 × 15 · empty bar');
    expect(bar.toJson()['intensity'], 'empty bar');
  });

  test('an imported N/A is not shown as a rep target', () {
    const hang = PlannedSet(reps: RepTarget.text('N/A'), rir: 0);

    expect(targetLabel(l10n, hang), 'RIR 0');
    expect(
      planSummary(
        l10n,
        const Slot(
          id: 'hang',
          exerciseId: 'dead-hang',
          sets: [hang, hang],
          inputMode: SetInputMode.time,
        ),
      ),
      '2 sets · RIR 0',
    );
    expect(
      targetLabel(l10n, const PlannedSet(reps: RepTarget.text('AMRAP'))),
      'AMRAP',
    );
  });
}
