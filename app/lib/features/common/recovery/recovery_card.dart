import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/recovery_providers.dart';
import '../../../domain/recovery/recovery.dart';
import '../../../domain/recovery/recovery_summary.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../stats/muscle_labels.dart';
import '../stats/stats_widgets.dart';
import 'body_figure.dart';

/// How recovered the lifter is, at a glance: the figure front and back,
/// what is ready and what still rests, and the way to a generated
/// workout. A tap opens the recovery map.
class RecoveryCard extends ConsumerWidget {
  const RecoveryCard({this.title, super.key});

  /// The card's heading; the recovery map's own name when not given.
  final String? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final state = ref.watch(recoveryProvider);
    return StatsCard(
      key: const Key('recovery_card'),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      onTap: () => context.push(recoveryRoute),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 104,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final side in BodySide.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title ?? l10n.recTitle,
                        style: AppText.cardTitle.copyWith(color: c.tx),
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, size: 22, color: c.li),
                  ],
                ),
                const SizedBox(height: 4),
                for (final line in _lines(l10n, state))
                  Text(
                    line,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.secondary.copyWith(color: c.mu),
                  ),
                const SizedBox(height: 4),
                _GenerateButton(onTap: () => context.push(generateRoute)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<String> _lines(AppLocalizations l10n, RecoveryState state) {
    if (state.isAllFresh) return [l10n.recAllFresh];
    final tired = tiredMuscles(state, limit: 3);
    final ready = readyRegions(state);
    return [
      if (tired.isNotEmpty)
        l10n.recCardTired(
          [
            for (final muscle in tired)
              '${muscleLabel(l10n, muscle.muscle)} '
                  '${l10n.recPercent(muscle.percent)}',
          ].join(', '),
        ),
      if (ready.isNotEmpty)
        l10n.recCardFresh(
          [for (final region in ready) regionLabel(l10n, region)].join(', '),
        ),
    ];
  }
}

/// Plain text button to a Smart workout for what is fresh.
class _GenerateButton extends StatelessWidget {
  const _GenerateButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: TextButton.icon(
      key: const Key('recovery_card_generate'),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        visualDensity: VisualDensity.compact,
      ),
      onPressed: onTap,
      icon: const Icon(Icons.auto_awesome_rounded, size: 16),
      label: Text(AppLocalizations.of(context).recGenerate),
    ),
  );
}
