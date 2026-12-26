import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/recovery_providers.dart';
import '../../domain/wellness/soreness.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/recovery/body_figure.dart';
import '../common/stats/muscle_labels.dart';
import '../common/stats/stats_widgets.dart';
import '../../data/wellness/check_in_providers.dart';
import 'check_in/check_in_text.dart';
import 'wellness_providers.dart';

/// Soreness on Today (docs/WELLNESS.md §3.3, board D8): the muscles still
/// recovering, most tired first, from the recovery model. A tap opens the
/// recovery map. Nothing while every muscle is fresh, or with Wellness or
/// its Soreness switch off.
class SorenessCard extends ConsumerWidget {
  const SorenessCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final soreness = ref.watch(sorenessProvider);
    if (soreness == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _Card(soreness: soreness),
    );
  }
}

class _Card extends ConsumerWidget {
  const _Card({required this.soreness});

  final Soreness soreness;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final state = ref.watch(recoveryProvider);
    final answered = ref.watch(
      checkInOfProvider(ref.watch(wellnessTodayProvider)),
    );
    final muscles = [
      for (final muscle in soreness.muscles) muscleLabel(l10n, muscle.muscle),
    ].join(', ');
    return StatsCard(
      key: const Key('today_soreness'),
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      onTap: () => context.push(recoveryRoute),
      child: Row(
        children: [
          SizedBox(
            height: 62,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final side in BodySide.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 3),
                    child: BodyFigure(
                      side: side,
                      freshnessOf: state.freshnessOf,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.wlSorenessOverline,
                  style: AppText.eyebrow.copyWith(color: c.mu),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.wlRecovering(muscles),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.cardTitleSm.copyWith(color: c.tx),
                ),
                if (answered != null)
                  Text(
                    l10n.ciYouSaid(answerText(l10n, answered.soreness)),
                    style: AppText.secondary.copyWith(color: c.mu),
                  )
                else if (soreness.workouts > 0)
                  Text(
                    l10n.wlFromWorkouts(soreness.workouts),
                    style: AppText.secondary.copyWith(color: c.mu),
                  ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 22, color: c.li),
        ],
      ),
    );
  }
}
