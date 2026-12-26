import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../domain/cardio/cardio_modality.dart';
import '../../domain/cardio/session_goal.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/cardio_text.dart';
import 'goal_text.dart';

/// The live view of a free session: with a goal, what is left of it and a
/// bar, then once reached the time so far and that the lifter may go on;
/// with no goal, the time so far only. [meters] is what GPS measured,
/// `null` when nothing measures the distance.
class GoalLive extends ConsumerWidget {
  const GoalLive({
    required this.goal,
    required this.modality,
    required this.seconds,
    this.meters,
    super.key,
  });

  final SessionGoal goal;
  final CardioModality modality;
  final int seconds;
  final num? meters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit = ref.watch(distanceUnitProvider);
    final progress = goalProgress(goal, seconds: seconds, meters: meters);
    final left = progress.left;
    final text = goalText(l10n, goal, modality, unit);
    final counter = progress.isReached || left == null
        ? formatStopwatch(seconds)
        : goal.kind == SessionGoalKind.time
        ? formatStopwatch(left.round())
        : l10n.gpsToGo(goalDistance(l10n, left, modality, unit));
    final measured = goal.kind != SessionGoalKind.distance || meters != null;
    final line = goal.isOpen
        ? l10n.cardioGoalOpenLive
        : progress.isReached
        ? l10n.cardioGoalReached
        : measured
        ? null
        : l10n.cardioGoalUnmeasuredLine;
    return Column(
      key: const Key('cardio_goal_live'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                text == null ? l10n.cardioGoalElapsed : l10n.cardioGoalOf(text),
                style: AppText.section.copyWith(
                  color: progress.isReached ? c.gr : c.tx,
                ),
              ),
            ),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  counter,
                  key: const Key('cardio_goal_counter'),
                  style: AppText.big.copyWith(
                    color: progress.isReached ? c.gr : c.tx,
                    fontFamily: AppFonts.mono,
                    fontSize: 30,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (!goal.isOpen && measured) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              key: const Key('cardio_goal_bar'),
              value: progress.fraction.clamp(0, 1).toDouble(),
              minHeight: 6,
              color: progress.isReached ? c.gr : c.ac,
              backgroundColor: c.ac.withValues(alpha: 0.18),
            ),
          ),
        ],
        if (line != null) ...[
          const SizedBox(height: 6),
          Text(
            line,
            key: const Key('cardio_goal_line'),
            style: AppText.secondary.copyWith(
              color: progress.isReached ? c.gr : c.mu,
            ),
          ),
        ],
        if (!progress.isReached && left != null && !goal.isOpen)
          Text(
            formatStopwatch(seconds),
            style: AppText.counter.copyWith(color: c.mu),
          ),
      ],
    );
  }
}
