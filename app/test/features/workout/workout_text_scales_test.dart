import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/plan/slot_summary.dart';
import 'package:soretoday/domain/settings/distance_unit.dart';
import 'package:soretoday/domain/settings/effort_scale.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/features/program/plan_text.dart';
import 'package:soretoday/features/workout/workout_text.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

const _press = Slot(
  id: 's',
  exerciseId: 'press',
  sets: [
    PlannedSet(type: SetType.warmup),
    PlannedSet(reps: RepTarget.range(6, 8), rir: 1),
    PlannedSet(reps: RepTarget.range(6, 8), rir: 2),
  ],
);

const _run = Slot(
  id: 'r',
  exerciseId: 'run',
  inputMode: SetInputMode.distance,
  sets: [PlannedSet(seconds: 1800, meters: 5000)],
);

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  test('a plan reads its effort on the lifter’s scale', () {
    expect(planSummary(en, _press), '2 × 6-8 · RIR 1-2');
    expect(
      planSummary(en, _press, scale: EffortScale.rpe),
      '2 × 6-8 · RPE 8-9',
    );
    expect(
      describeSlot(en, SlotSummary.of(_press), scale: EffortScale.rpe),
      contains('RPE 8–9'),
    );
  });

  test('a set’s target reads on the scale, half steps kept', () {
    const set = PlannedSet(reps: RepTarget.range(6, 8), rir: 1.5);
    expect(targetLabel(en, set), '6-8 · RIR 1.5');
    expect(targetLabel(en, set, scale: EffortScale.rpe), '6-8 · RPE 8.5');
  });

  test('a run’s plan names its time and distance in the lifter’s unit', () {
    expect(planSummary(en, _run), '1 set · 30:00 · 5 km');
    expect(
      planSummary(en, _run, distance: DistanceUnit.mi),
      '1 set · 30:00 · 3.11 mi',
    );
    expect(
      targetLabel(en, _run.sets.single, distance: DistanceUnit.km),
      '30:00 · 5 km',
    );
  });

  test('a run is shown as time and distance, its column as time', () {
    expect(loadColumnName(en, SetInputMode.distance, WeightUnit.kg), 'Time');
  });
}
