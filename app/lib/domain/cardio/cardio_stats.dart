import 'package:collection/collection.dart';

import '../stats/periods.dart';
import 'cardio_log.dart';
import 'cardio_modality.dart';

/// Time, distance and sessions added up.
class CardioTotal {
  const CardioTotal({this.seconds = 0, this.meters = 0, this.sessions = 0});

  final int seconds;
  final num meters;
  final int sessions;

  CardioTotal operator +(CardioActivity a) => CardioTotal(
    seconds: seconds + a.seconds,
    meters: meters + a.meters,
    sessions: sessions + 1,
  );
}

/// The cardio of one week, per modality.
class CardioWeek {
  const CardioWeek(this.weekStart, this.byModality);

  final DateTime weekStart;
  final Map<CardioModality, CardioTotal> byModality;

  int get seconds => byModality.values.fold(0, (sum, t) => sum + t.seconds);
  num get meters => byModality.values.fold<num>(0, (sum, t) => sum + t.meters);
}

/// The last [weeks] weeks up to the week of [now], oldest first, empty
/// weeks included.
List<CardioWeek> cardioWeeks(
  Iterable<CardioActivity> activities, {
  required DateTime now,
  int weeks = 8,
}) {
  final last = weekStartOf(now);
  final starts = [for (var i = weeks - 1; i >= 0; i--) addWeeks(last, -i)];
  final totals = {
    for (final start in starts) start: <CardioModality, CardioTotal>{},
  };
  for (final a in activities) {
    final week = totals[weekStartOf(a.at)];
    if (week == null) continue;
    week[a.modality] = (week[a.modality] ?? const CardioTotal()) + a;
  }
  return [for (final start in starts) CardioWeek(start, totals[start]!)];
}

/// Everything done on each modality, most time first.
Map<CardioModality, CardioTotal> totalsByModality(
  Iterable<CardioActivity> activities,
) {
  final totals = <CardioModality, CardioTotal>{};
  for (final a in activities) {
    totals[a.modality] = (totals[a.modality] ?? const CardioTotal()) + a;
  }
  final order = totals.keys.sortedBy<num>((m) => -totals[m]!.seconds);
  return {for (final m in order) m: totals[m]!};
}

/// A pace on a day: seconds per kilometre.
typedef PacePoint = ({DateTime at, double pace});

/// The pace of every session on [modality] (running counts outside and on
/// the treadmill together) of at least [minMeters], oldest first: by
/// default a kilometre, 300 m for a swim.
List<PacePoint> paceTrend(
  Iterable<CardioActivity> activities,
  CardioModality modality, {
  num? minMeters,
}) {
  final least = minMeters ?? (modality == CardioModality.swim ? 300 : 1000);
  return [
    for (final a in activities)
      if (_sameFamily(a.modality, modality) &&
          a.meters >= least &&
          a.meters > 0)
        (at: a.at, pace: a.pace!),
  ];
}

/// The fastest time over a distance, from a session or a segment that
/// covered at least that far, at its average pace.
class BestEffort {
  const BestEffort({
    required this.meters,
    required this.seconds,
    required this.at,
  });

  final int meters;
  final int seconds;
  final DateTime at;
}

/// The distances best efforts are kept for on [modality].
List<int> effortDistances(CardioModality modality) =>
    switch (modality.paceStyle) {
      PaceStyle.per500m => const [500, 2000, 5000],
      PaceStyle.per100m => const [400, 1000, 1500],
      PaceStyle.speed => const [5000, 10000, 20000],
      _ when modality.isRunning => const [1000, 5000, 10000, 21097],
      _ => const [1000, 5000],
    };

/// The best effort over each of [effortDistances] on [modality] (and its
/// family); a distance never covered is left out.
List<BestEffort> bestEfforts(
  Iterable<CardioActivity> activities,
  CardioModality modality,
) {
  final efforts = [
    for (final a in activities)
      if (_sameFamily(a.modality, modality)) ...a.efforts,
  ];
  return [
    for (final meters in effortDistances(modality))
      if (efforts
              .where((e) => e.meters >= meters)
              .sortedBy<num>((e) => e.pace)
              .firstOrNull
          case final best?)
        BestEffort(
          meters: meters,
          seconds: (best.pace * meters / 1000).round(),
          at: best.at,
        ),
  ];
}

/// The longest session by time and the farthest by distance.
({CardioActivity? longest, CardioActivity? farthest}) longestSessions(
  Iterable<CardioActivity> activities,
) => (
  longest: activities.sortedBy<num>((a) => -a.seconds).firstOrNull,
  farthest: activities
      .where((a) => a.meters > 0)
      .sortedBy<num>((a) => -a.meters)
      .firstOrNull,
);

bool _sameFamily(CardioModality a, CardioModality b) =>
    a == b || (a.isRunning && b.isRunning);
