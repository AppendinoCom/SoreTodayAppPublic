import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/eased_cardio.dart';
import '../../../domain/wellness/workout_readiness.dart';
import '../../common/cardio_text.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../wellness/wellness.dart';

/// The banner at the top of a workout kept at last time's weights or made
/// lighter for the day's Readiness (docs/wellness/READINESS_PLAN.md
/// §11.4.2, board x7), with *Undo*: the removed sets come back, the RIR
/// patch and the held weights go, and the day is *Train as planned*.
class ReadinessWorkoutBanner extends ConsumerWidget {
  const ReadinessWorkoutBanner({
    required this.workoutId,
    required this.mark,
    this.change,
    super.key,
  });

  final String workoutId;
  final WorkoutReadiness mark;

  /// What easing changed in the cardio, when it can be said.
  final CardioEaseChange? change;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        key: Key('readiness_banner_${mark.level.name}'),
        padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
        decoration: BoxDecoration(
          color: c.am.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(AppRadii.field),
        ),
        child: Row(
          children: [
            Icon(Icons.speed_rounded, size: 18, color: c.am),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                readinessBannerText(l10n, mark, change: change),
                style: AppText.caption.copyWith(
                  color: c.tx,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            TextButton(
              key: const Key('readiness_banner_undo'),
              onPressed: () =>
                  ref.read(readinessApplierProvider).undo(workoutId),
              child: Text(
                easedCardioOnly(mark) ? l10n.rdKeepOriginal : l10n.noticeUndo,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What the banner says about the workout marked [mark].
String readinessBannerText(
  AppLocalizations l10n,
  WorkoutReadiness mark, {
  CardioEaseChange? change,
}) {
  final score = mark.score;
  final lighter = mark.level == ReadinessEase.lighter;
  if (lighter && easedCardioOnly(mark)) {
    if (change != null) {
      final text = easedCardioText(l10n, change);
      return score == null ? text : l10n.rdEasedWhy(score, text);
    }
    return score == null
        ? l10n.rdWorkoutEasierPlain
        : l10n.rdWorkoutEasier(score);
  }
  if (score == null) {
    return lighter ? l10n.rdWorkoutLighterPlain : l10n.rdWorkoutHoldPlain;
  }
  return lighter ? l10n.rdWorkoutLighter(score) : l10n.rdWorkoutHold(score);
}

/// What easing changed in the cardio: the intervals it replaced, or how
/// much shorter it is.
String easedCardioText(AppLocalizations l10n, CardioEaseChange change) =>
    switch (change.intervals) {
      final intervals? => l10n.rdEasedIntervals(
        intervals.rounds,
        formatStopwatch(intervals.work.seconds ?? 0),
        formatStopwatch(change.mainAfter),
        change.zone,
      ),
      null => l10n.rdEasedShorter(
        change.zone,
        formatStopwatch(change.mainAfter),
        formatStopwatch(change.mainBefore),
      ),
    };

/// The workout's title: an eased interval session is not called by its
/// planned name (*Intervals*) but by what it is now.
String? easedWorkoutTitle(AppLocalizations l10n, CardioEaseChange? change) =>
    change?.intervals == null ? null : l10n.rdEasedTitle(change!.zone);
