import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/body_weight_providers.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../domain/body_weight/body_weight.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../l10n/generated/app_localizations.dart';
import '../program/program.dart';
import 'weight_tab.dart';
import 'body_weight_text.dart';

/// A row on the home screen with the last weigh-in and how it moved; a tap
/// opens the body weight screen. Before the first weigh-in it invites one.
class BodyWeightCard extends ConsumerWidget {
  const BodyWeightCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final weighIns = ref.watch(weighInsProvider).value;
    if (weighIns == null) return const SizedBox.shrink();
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final unit = prefs.weightUnit;
    final today = CalendarDay.of(ref.watch(clockProvider)());
    // The change since the weigh-in before, only when that one is recent:
    // a change across months or years says nothing of now.
    final last = latestWeighInChange(weighIns, goal: prefs.bodyWeightGoal);
    final delta = last?.change;
    return SurfaceCard(
      key: const Key('body_weight_card'),
      onTap: () => context.push(bodyWeightRoute),
      child: Row(
        children: [
          IconTile(Icons.monitor_weight_outlined, color: c.pu, tint: c.pul),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow(l10n.bodyAreaTitle),
                const SizedBox(height: 4),
                Text(
                  last == null
                      ? l10n.bodyLogFirst
                      : bodyWeightLabel(l10n, unit, last.weighIn.kilograms),
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(
                    children: [
                      if (last == null)
                        TextSpan(text: l10n.bodyLogFirstHint)
                      else ...[
                        TextSpan(
                          text: weighInDay(l10n, last.weighIn.day, today),
                        ),
                        if (delta != null) ...[
                          const TextSpan(text: ' · '),
                          TextSpan(
                            text: weightChangeLabel(l10n, unit, delta),
                            style: TextStyle(
                              color: trendColor(c, last.trend),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption.copyWith(color: c.mu),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 20, color: c.li),
        ],
      ),
    );
  }
}
