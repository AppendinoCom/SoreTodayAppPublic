import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/generator/conditioning.dart';
import '../../domain/generator/session_target.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/exercise_placeholder.dart';
import '../common/stats/muscle_labels.dart';
import '../common/stats/stats_widgets.dart';
import 'adapted_day_offer.dart';
import 'generate_controller.dart';
import 'smart_labels.dart';
import 'smart_readiness_line.dart';

/// What the session is about, why, how big and how long, and the
/// muscles it targets with their recovery and week so far.
class SmartSummary extends StatelessWidget {
  const SmartSummary({required this.state, super.key});

  final GenerateState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final workout = state.workout;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            sessionTitle(l10n, workout),
            style: AppText.section.copyWith(color: c.tx),
          ),
          const SizedBox(height: 2),
          Text(
            key: const Key('gen_summary'),
            [
              l10n.exCount(workout.picks.length),
              withWas(
                l10n,
                l10n.genSets(workout.workSets),
                workout.uncutWorkSets == workout.workSets
                    ? null
                    : '${workout.uncutWorkSets}',
              ),
              withWas(
                l10n,
                l10n.smartEstimate(workout.estimatedMinutes, state.minutes),
                workout.uncutEstimatedMinutes == workout.estimatedMinutes
                    ? null
                    : '${workout.uncutEstimatedMinutes}',
              ),
            ].join(' · '),
            style: AppText.secondary.copyWith(color: c.mu),
          ),
          const SizedBox(height: 2),
          Text(
            key: const Key('gen_why'),
            sessionWhy(l10n, state.choice, workout),
            style: AppText.caption.copyWith(color: c.acd),
          ),
          if (workout.hasSupersets)
            Text(
              l10n.smartSupersets,
              style: AppText.caption.copyWith(color: c.mu),
            ),
          const SizedBox(height: 10),
          for (final target in workout.target.targets.take(6))
            _TargetLine(target: target),
          const SizedBox(height: 6),
          Text(
            l10n.smartTargetLegend,
            style: AppText.caption.copyWith(color: c.mu),
          ),
        ],
      ),
    );
  }
}

/// One muscle the session aims at, as a line of text: the muscle in its
/// region's colour, then how far the week gets.
class _TargetLine extends StatelessWidget {
  const _TargetLine({required this.target});

  final TargetMuscle target;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final colors = regionColorsOf(context, target.muscle);
    return Padding(
      key: Key('gen_target_${target.muscle}'),
      padding: const EdgeInsets.only(bottom: 4),
      child: Text.rich(
        TextSpan(
          text: muscleLabel(l10n, target.muscle),
          style: TextStyle(color: colors.ink, fontWeight: FontWeight.w600),
          children: [
            TextSpan(
              text:
                  '  ${l10n.smartTargetShort(target.percent, target.weeklySets.round(), target.weeklyTarget)}',
              style: TextStyle(color: c.mu, fontWeight: FontWeight.w400),
            ),
          ],
        ),
        style: AppText.secondary,
      ),
    );
  }
}

/// The cardio block of the session, before or after the lifting; a tap
/// changes it, the cross leaves it out.
class ConditioningCard extends StatelessWidget {
  const ConditioningCard({
    required this.block,
    required this.onRemove,
    required this.onChange,
    this.before,
    super.key,
  });

  final ConditioningBlock block;

  /// The block before Readiness made it easy, shown struck through.
  final ConditioningBlock? before;
  final VoidCallback onRemove;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final (title, line) = _texts(l10n, block);
    final before = this.before;
    return StatsCard(
      key: const Key('gen_conditioning'),
      padding: const EdgeInsets.fromLTRB(16, 12, 2, 12),
      onTap: onChange,
      child: Row(
        children: [
          Icon(Icons.directions_run_rounded, color: c.acd),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (before != null)
                  Text(
                    '${_texts(l10n, before).$1} · '
                    '${l10n.minutesShort(before.minutes)}',
                    key: const Key('gen_conditioning_before'),
                    style: AppText.caption.copyWith(
                      color: c.mu,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                Text(title, style: AppText.cardTitleSm.copyWith(color: c.tx)),
                Text(line, style: AppText.secondary.copyWith(color: c.mu)),
              ],
            ),
          ),
          IconButton(
            key: const Key('gen_conditioning_remove'),
            tooltip: l10n.genRemove,
            icon: Icon(Icons.close_rounded, color: c.li, size: 20),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }

  static (String, String) _texts(
    AppLocalizations l10n,
    ConditioningBlock block,
  ) => switch (block.placement) {
    CardioBlockPlacement.warmUp => (
      l10n.smartCardioWarmUp,
      l10n.smartCardioWarmUpLine(block.minutes),
    ),
    CardioBlockPlacement.finisher => (
      l10n.smartConditioning,
      l10n.smartConditioningLine(block.minutes),
    ),
    CardioBlockPlacement.zone2 => (
      l10n.smartCardioZone2,
      l10n.smartCardioZone2Line(block.minutes),
    ),
  };
}

/// Asks what cardio the session should have; `null` when dismissed.
Future<CardioBlockChoice?> pickCardioBlock(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final options = [
    (CardioBlockChoice.auto, l10n.smartCardioAuto, l10n.smartCardioAutoHint),
    (
      CardioBlockChoice.warmUp,
      l10n.smartCardioWarmUp,
      l10n.smartCardioWarmUpHint,
    ),
    (
      CardioBlockChoice.finisher,
      l10n.smartConditioning,
      l10n.smartCardioFinisherHint,
    ),
    (CardioBlockChoice.zone2, l10n.smartCardioZone2, l10n.smartCardioZone2Hint),
    (CardioBlockChoice.none, l10n.smartCardioNone, null),
  ];
  return showModalBottomSheet<CardioBlockChoice>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              l10n.smartCardioChoose,
              style: AppText.section.copyWith(color: context.c.tx),
            ),
          ),
          for (final (choice, title, hint) in options)
            ListTile(
              key: Key('gen_cardio_${choice.name}'),
              title: Text(title),
              subtitle: hint == null ? null : Text(hint),
              onTap: () => Navigator.of(context).pop(choice),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

/// Today's program day made fit for this gym, ready to start.
class AdaptedDayCard extends StatelessWidget {
  const AdaptedDayCard({required this.offer, required this.onStart, super.key});

  final AdaptedDayOffer offer;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final made = offer.day.made;
    return StatsCard(
      key: const Key('gen_adapted'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.event_repeat_rounded, size: 20, color: c.acd),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.smartAdaptedTitle,
                  style: AppText.cardTitleSm.copyWith(color: c.tx),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            offer.isPaused
                ? l10n.smartAdaptedPaused(
                    l10n.plan(offer.dayName),
                    l10n.plan(offer.programName),
                  )
                : l10n.smartAdaptedBody(
                    l10n.plan(offer.dayName),
                    l10n.plan(offer.programName),
                    made.length,
                  ),
            style: AppText.secondary.copyWith(color: c.mu),
          ),
          for (final swap in made)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.smartAdaptedSwap(
                  swap.original.name,
                  swap.replacement!.name,
                ),
                style: AppText.caption.copyWith(color: c.tx),
              ),
            ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const Key('gen_adapted_start'),
            onPressed: onStart,
            icon: const Icon(Icons.play_arrow_rounded, size: 20),
            label: Text(l10n.smartAdaptedStart),
          ),
        ],
      ),
    );
  }
}
