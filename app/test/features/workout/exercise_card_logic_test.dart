import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/distance_unit.dart';
import 'package:soretoday/domain/settings/effort_scale.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/features/workout/exercise_card_logic.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

LoggedSet _set({
  SetType type = SetType.working,
  num? weight,
  String? weightText,
  int? reps,
  int? seconds,
  num? meters,
  num? rir,
}) => LoggedSet(
  type: type,
  index: 0,
  loggedAt: DateTime.utc(2026, 12, 8),
  weight: weight,
  weightText: weightText,
  reps: reps,
  seconds: seconds,
  meters: meters,
  rir: rir,
);

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  const kg = WeightUnit.kg;

  test('a logged set reads as load, reps and the RIR it was logged with', () {
    expect(
      loggedSetText(en, _set(weight: 80, reps: 8), SetInputMode.numeric, kg),
      '80 kg × 8',
    );
    expect(
      loggedSetText(
        en,
        _set(weight: 80, reps: 8, rir: 2),
        SetInputMode.numeric,
        kg,
      ),
      '80 kg × 8 · RIR 2',
    );
    expect(
      loggedSetText(
        en,
        _set(weight: 80, reps: 8, rir: 2),
        SetInputMode.numeric,
        kg,
        scale: EffortScale.rpe,
      ),
      '80 kg × 8 · RPE 8',
    );
  });

  test('a warm-up never shows an RIR', () {
    expect(
      loggedSetText(
        en,
        _set(type: SetType.warmup, weight: 40, reps: 10, rir: 3),
        SetInputMode.numeric,
        kg,
      ),
      '40 kg × 10',
    );
  });

  test('pounds, text loads, holds, times and runs', () {
    expect(
      loggedSetText(
        en,
        _set(weight: 100, reps: 5),
        SetInputMode.numeric,
        WeightUnit.lb,
      ),
      '220.5 lb × 5',
    );
    expect(
      loggedSetText(
        en,
        _set(weightText: 'red band', reps: 12),
        SetInputMode.text,
        kg,
      ),
      'red band × 12',
    );
    expect(
      loggedSetText(
        en,
        _set(type: SetType.hold, weight: 30, seconds: 30),
        SetInputMode.numeric,
        kg,
      ),
      '30 kg · 30 s',
    );
    expect(loggedSetText(en, _set(weight: 45), SetInputMode.time, kg), '45 s');
    expect(
      loggedSetText(
        en,
        _set(seconds: 1530, meters: 5200),
        SetInputMode.distance,
        kg,
        distance: DistanceUnit.km,
      ),
      '25:30 · 5.2 km',
    );
  });
}
