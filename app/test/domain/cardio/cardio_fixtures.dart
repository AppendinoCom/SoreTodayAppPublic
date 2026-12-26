import 'package:soretoday/domain/cardio/cardio_log.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_paces.dart';

/// Monday 7 December 2026, 18:00.
final monday = DateTime(2026, 12, 7, 18);

DateTime daysAgo(int days, {DateTime? from}) =>
    (from ?? monday).subtract(Duration(days: days));

/// A cardio session done [ago] days before [from] (default [monday]).
CardioActivity activity(
  int ago, {
  CardioModality modality = CardioModality.outdoorRun,
  int minutes = 30,
  num meters = 0,
  bool hard = false,
  DateTime? from,
}) {
  final at = daysAgo(ago, from: from);
  return CardioActivity(
    workoutId: 'w$ago-${modality.id}',
    exerciseId: 'e-${modality.id}',
    at: at,
    modality: modality,
    seconds: minutes * 60,
    meters: meters,
    isHard: hard,
    efforts: [
      if (meters >= 400)
        CardioEffort(
          modality: modality,
          meters: meters,
          seconds: minutes * 60,
          at: at,
        ),
    ],
  );
}

/// One easy session ten days before [monday]: cardio has been done lately,
/// so the week is not an easy start.
List<CardioActivity> get settledIn => [activity(10)];
