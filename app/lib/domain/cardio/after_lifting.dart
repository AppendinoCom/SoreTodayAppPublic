import 'dart:math' as math;

import 'package:collection/collection.dart';

import 'cardio_modality.dart';
import 'cardio_muscles.dart';
import 'cardio_prefs.dart';
import 'cardio_session.dart';
import 'guided_session.dart';
import 'modality_choice.dart';

/// No block after lifting shorter than this.
const minAfterLiftingMinutes = 8;

/// A block after a leg-heavy session stays this short at most: easy
/// zone 2, never more.
const legDayBlockMinutes = 15;

/// What a block after lifting is done on: the preferred activity when
/// the lifter does it and [available] has it, else the machine of
/// [available] that spares the legs most, else anything suited to easy
/// work. Outside, an outing or what the lifter does not do is never the
/// fallback: the lifter is at the gym.
CardioModality afterLiftingModality(
  CardioPrefs prefs,
  Set<CardioModality> available,
) {
  final usable = prefs.doneOf(available);
  final preferred = prefs.preferredAmong(prefs.afterLifting, usable);
  if (preferred != null) return preferred;
  final machines = {
    for (final m in usable)
      if (!m.isOutdoors && !m.isOuting) m,
  };
  final suited = suitedTo(CardioSessionType.easy);
  return suited
          .where(machines.contains)
          .sortedBy<num>((m) => m.legLoad)
          .firstOrNull ??
      suited.firstWhereOrNull(usable.contains) ??
      machines.firstOrNull ??
      CardioModality.walk;
}

/// Minutes of today's block after lifting: the lifter's length, at most
/// [legDayBlockMinutes] after a [legDay], and no more than the
/// [minutesLeft] of the week's target (but not under
/// [minAfterLiftingMinutes]). `null` when the block is off, no cardio is
/// planned, or the week's target is met.
int? afterLiftingMinutes(
  CardioPrefs prefs, {
  required int minutesLeft,
  bool legDay = false,
}) {
  if (!prefs.plansCardio || !prefs.afterLifting.on || minutesLeft <= 0) {
    return null;
  }
  var minutes = prefs.afterLifting.minutes;
  if (legDay) minutes = math.min(minutes, legDayBlockMinutes);
  return math.min(minutes, math.max(minAfterLiftingMinutes, minutesLeft));
}

/// The block after lifting: easy zone 2 for [minutes] on [modality],
/// with no warm-up (the lifting was one).
CardioSession afterLiftingSession(CardioModality modality, int minutes) =>
    buildGuidedSession(
      GuidedIntent.fatBurn,
      modality,
      minutes: minutes,
      afterLifting: true,
    );
