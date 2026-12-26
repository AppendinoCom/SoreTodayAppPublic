import 'package:collection/collection.dart';

import 'cardio_context.dart';
import 'cardio_modality.dart';
import 'cardio_prefs.dart';
import 'cardio_session.dart';
import 'session_builder.dart';
import 'cardio_muscles.dart';

const _m = CardioModality.values;

/// The modalities that suit a session type, best first; a walk is no
/// interval session and a jump rope no long one. Swimming takes every
/// kind but hills and HIIT; cycling outside every kind but HIIT; a hike
/// is only easy or long. Another activity suits none: it is only logged.
List<CardioModality> suitedTo(CardioSessionType type) => switch (type) {
  CardioSessionType.recoveryWalk => const [
    CardioModality.walk,
    CardioModality.treadmill,
    CardioModality.elliptical,
    CardioModality.bike,
    CardioModality.rowing,
    CardioModality.swim,
    CardioModality.outdoorCycle,
  ],
  CardioSessionType.hiit => const [
    CardioModality.airBike,
    CardioModality.rowing,
    CardioModality.bike,
    CardioModality.skiErg,
    CardioModality.elliptical,
    CardioModality.jumpRope,
    CardioModality.stairClimber,
    CardioModality.treadmill,
    CardioModality.outdoorRun,
  ],
  CardioSessionType.hills => const [
    CardioModality.treadmill,
    CardioModality.outdoorRun,
    CardioModality.stairClimber,
    CardioModality.bike,
    CardioModality.airBike,
    CardioModality.elliptical,
    CardioModality.outdoorCycle,
  ],
  CardioSessionType.runWalk => const [
    CardioModality.outdoorRun,
    CardioModality.treadmill,
  ],
  CardioSessionType.long => [
    for (final m in _m)
      if (m != CardioModality.jumpRope &&
          m != CardioModality.airBike &&
          m.isSuggested)
        m,
  ],
  CardioSessionType.easy => [
    for (final m in _m)
      if (m != CardioModality.walk && m.isSuggested) m,
  ],
  CardioSessionType.tempo || CardioSessionType.intervals => [
    for (final m in _m)
      if (m != CardioModality.walk && m != CardioModality.hike && m.isSuggested)
        m,
  ],
};

/// The modality to do a [type] session on, from what [context] has:
///
/// * tired legs: the one that spares them most;
/// * a running focus: running, outside first;
/// * the lifter's favourite when it suits;
/// * otherwise the one least used of late, not yesterday's ([avoid]).
///
/// An outing (a swim, a ride, a hike) is chosen only when it is the
/// lifter's favourite: the app does not send a lifter to the pool or the
/// hills unasked. What the lifter does not do (`CardioPrefs.skipped`) is
/// never chosen. Never empty-handed: without anything suitable, a run
/// outside, or the first activity the lifter does.
CardioModality chooseModality(
  CardioSessionType type,
  CardioContext context, {
  CardioModality? avoid,
}) {
  final prefs = context.prefs;
  final favourite = prefs.favourite;
  final available = prefs.doneOf(context.available);
  final suited = suitedTo(type)
      .where(available.contains)
      .where((m) => !m.isOuting || m == favourite)
      .toList();
  if (suited.isEmpty) {
    return available.contains(CardioModality.walk) &&
            type == CardioSessionType.recoveryWalk
        ? CardioModality.walk
        : available.firstWhereOrNull((m) => !m.isOuting) ?? _anyDone(prefs);
  }
  if (context.legFreshness < tiredLegs || context.legsNeededSoon) {
    return suited.sortedBy<num>((m) => m.legLoad).first;
  }
  final focus = context.prefs.focus;
  if (focus != RunFocus.keepFit || type == CardioSessionType.runWalk) {
    final running = suited.firstWhereOrNull((m) => m.isRunning);
    if (running != null) return running;
  }
  if (favourite != null && suited.contains(favourite)) return favourite;
  if (type == CardioSessionType.recoveryWalk) return suited.first;
  return _leastUsed(suited, context, avoid);
}

/// A run outside, unless the lifter does not run: then the first
/// activity they do that needs nothing.
CardioModality _anyDone(CardioPrefs prefs) =>
    [
      CardioModality.outdoorRun,
      CardioModality.walk,
      ..._m.where((m) => m.isSuggested && !m.isOuting),
    ].firstWhereOrNull(prefs.does) ??
    CardioModality.outdoorRun;

CardioModality _leastUsed(
  List<CardioModality> suited,
  CardioContext context,
  CardioModality? avoid,
) {
  final since = context.now.subtract(const Duration(days: 14));
  final uses = {for (final m in suited) m: 0};
  for (final a in context.history) {
    if (a.at.isBefore(since)) continue;
    uses.update(a.modality, (n) => n + 1, ifAbsent: () => 0);
  }
  int score(CardioModality m) =>
      (uses[m] ?? 0) * 10 + (m == avoid ? 5 : 0) + suited.indexOf(m);
  return suited.sortedBy<num>(score).first;
}
