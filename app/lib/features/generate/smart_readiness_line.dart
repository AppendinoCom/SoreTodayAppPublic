import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/generator/smart_workout.dart';
import '../../domain/wellness/workout_readiness.dart';
import '../../l10n/generated/app_localizations.dart';
import '../wellness/wellness.dart' show SmartReadinessChange;

/// The line the day's Readiness answer puts in the *Coming up* card
/// (READINESS_PLAN.md §11.6, board x9): *Readiness 28: fewer sets, no
/// added weight, easy cardio*, why, and **Change**.
class SmartReadinessLine extends StatelessWidget {
  const SmartReadinessLine({required this.workout, super.key});

  final SmartWorkout workout;

  @override
  Widget build(BuildContext context) {
    final readiness = workout.readiness.adjustment;
    if (!readiness.changesAnything) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final lighter = readiness.lighter;
    return Padding(
      padding: const EdgeInsets.only(right: 8, bottom: 6),
      child: Container(
        key: const ValueKey('gen_readiness_line'),
        padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
        decoration: BoxDecoration(
          color: lighter ? c.aml : c.seg,
          borderRadius: BorderRadius.circular(AppRadii.cardSm),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                Icons.speed_rounded,
                size: 18,
                color: lighter ? c.am : c.tx,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    smartReadinessText(l10n, workout),
                    key: const ValueKey('gen_readiness_text'),
                    style: AppText.bodySm.copyWith(
                      color: c.tx,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    lighter
                        ? l10n.smReadinessLighterWhy
                        : l10n.smReadinessHoldWhy,
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                ],
              ),
            ),
            const SmartReadinessChange(),
          ],
        ),
      ),
    );
  }
}

/// What Readiness changed about [workout]: *Readiness 48: same weights as
/// last time*, *Readiness 28: fewer sets, no added weight, easy cardio*
/// (the cardio only when the workout has a block). Without a score, the
/// same without it.
String smartReadinessText(AppLocalizations l10n, SmartWorkout workout) {
  final readiness = workout.readiness.adjustment;
  final score = readiness.score;
  final cardio = workout.conditioning != null;
  return switch ((readiness.level, score)) {
    (ReadinessEase.hold, final s?) => l10n.smReadinessHold(s),
    (ReadinessEase.hold, null) => l10n.smReadinessHoldPlain,
    (_, final s?) when cardio => l10n.smReadinessLighterCardio(s),
    (_, final s?) => l10n.smReadinessLighter(s),
    (_, null) when cardio => l10n.smReadinessLighterCardioPlain,
    (_, null) => l10n.smReadinessLighterPlain,
  };
}

/// The note under the exercises when Readiness held weights the
/// progression would have raised; `null` when it held none.
String? smartHeldNote(AppLocalizations l10n, SmartWorkout workout) {
  final names = [
    for (final pick in workout.picks)
      if (pick.load?.held ?? false) pick.exercise.name,
  ];
  if (names.isEmpty) return null;
  final list = names.length == 1
      ? names.single
      : l10n.smNamesAnd(names.take(names.length - 1).join(', '), names.last);
  return l10n.smHeldNote(list);
}

/// `12 sets (was 15)`: [now] and, when Readiness changed it, what it was.
String withWas(AppLocalizations l10n, String now, String? was) =>
    was == null ? now : '$now ${l10n.smWas(was)}';
