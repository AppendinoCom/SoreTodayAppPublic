import 'package:collection/collection.dart';

import 'cardio_context.dart';
import 'cardio_modality.dart';
import 'cardio_paces.dart';
import 'cardio_prefs.dart';
import 'cardio_segment.dart';
import 'cardio_session.dart';
import 'modality_choice.dart';
import 'cardio_muscles.dart';

/// A short cardio block for the end of a strength workout, for the
/// workout generator to append:
///
/// * fresh legs and a goal of fat loss or fitness: a HIIT finisher of
///   about [minutes] (8 to 12) on a machine that spares the legs;
/// * otherwise 10 to 20 minutes of easy zone 2.
///
/// [available] is what the gym has (`availableModalities`); [legFreshness]
/// how fresh the legs are after the workout's own sets, 0 to 1. An outing
/// (a swim, a ride, a hike) is never a finisher, nor anything the lifter
/// does not do ([skipped]).
CardioSession cardioFinisher({
  required Set<CardioModality> available,
  CardioGoal goal = CardioGoal.generalFitness,
  double legFreshness = 1,
  int minutes = 12,
  Iterable<CardioEffort> efforts = const [],
  Set<CardioModality> skipped = const {},
  DateTime? now,
}) {
  final at = now ?? DateTime(2000);
  final usable = {
    for (final m in available)
      if (!m.isOuting && !skipped.contains(m)) m,
  };
  final context = CardioContext(
    now: at,
    available: usable,
    prefs: CardioPrefs(goal: goal, skipped: skipped),
    legFreshness: legFreshness,
  );
  final hard = !goal.isLiftingFirst && legFreshness >= tiredLegs;
  if (hard) {
    final modality = chooseModality(CardioSessionType.hiit, context);
    return _finisher(modality, minutes.clamp(8, 12));
  }
  final modality = _gentlest(usable, context);
  final paces = modality.paceStyle == PaceStyle.none || now == null
      ? null
      : pacesFor(modality, efforts, now: at);
  return CardioSession(
    type: CardioSessionType.easy,
    modality: modality,
    segments: [
      CardioSegment(
        seconds: minutes.clamp(10, 20) * 60,
        target: CardioTarget(
          kind: SegmentKind.steady,
          effort: 4,
          paceFrom: paces?.easy.from,
          paceTo: paces?.easy.to,
        ),
      ),
    ],
  );
}

/// No warm-up: the lifting was one. Bursts of 20 seconds with 40 easy,
/// then two minutes to wind down.
CardioSession _finisher(CardioModality modality, int minutes) {
  final rounds = minutes - 2;
  CardioSegment part(SegmentKind kind, int effort, int seconds) =>
      CardioSegment(
        seconds: seconds,
        target: CardioTarget(kind: kind, effort: effort),
      );
  return CardioSession(
    type: CardioSessionType.hiit,
    modality: modality,
    segments: [
      for (var i = 0; i < rounds; i++) ...[
        part(SegmentKind.work, 9, 20),
        part(SegmentKind.recovery, 2, 40),
      ],
      part(SegmentKind.cooldown, 2, 120),
    ],
  );
}

CardioModality _gentlest(Set<CardioModality> available, CardioContext context) {
  final suited = suitedTo(CardioSessionType.easy)
      .where(available.contains)
      .sortedBy<num>((m) => m.legLoad);
  return suited.firstOrNull ??
      (available.contains(CardioModality.walk)
          ? CardioModality.walk
          : chooseModality(CardioSessionType.easy, context));
}
