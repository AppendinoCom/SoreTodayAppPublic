import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/cardio_providers.dart';
import '../../data/providers.dart';
import '../../domain/cardio/cardio_stats.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/stats_widgets.dart';

/// Cardio on the History progress: this week's minutes, a tap opens the
/// cardio progress.
class CardioHistoryCard extends ConsumerWidget {
  const CardioHistoryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final weeks = cardioWeeks(
      ref.watch(cardioActivitiesProvider),
      now: ref.watch(clockProvider)(),
      weeks: 1,
    );
    final minutes = (weeks.single.seconds / 60).round();
    return StatsCard(
      key: const Key('cardio_history_card'),
      onTap: () => context.push(cardioProgressRoute),
      child: Row(
        children: [
          Icon(Icons.directions_run_rounded, color: c.ac),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.cardioProgressTitle,
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
                Text(
                  minutes == 0
                      ? l10n.cardioHistoryCardNone
                      : l10n.cardioHistoryCardLine(minutes),
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: c.li),
        ],
      ),
    );
  }
}
