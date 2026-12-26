import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/today/wellness_today.dart';
import '../../../domain/wellness/biomarker_trend.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/proposal_day.dart' show healthStoreName;
import '../../common/stats/stats_widgets.dart';
import '../readiness/readiness_text.dart';
import '../trends/trend_providers.dart';
import '../wellness_providers.dart';
import '../wellness_text.dart';
import 'day_hero_states.dart';
import 'day_parts.dart';
import 'day_providers.dart';
import 'day_text.dart';

/// Tonight (docs/APP_FOCUS.md 3.2, 3): when to be in bed for the sleep
/// needed, and the sleep debt. A tap opens today's Sleep page, which
/// spells out sleep needed and the bank.
class TonightCard extends ConsumerWidget {
  const TonightCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final tonight = ref.watch(tonightProvider);
    final bedtime = tonight.bedtimeMinute;
    final needed = durationText(l10n, tonight.neededMinutes);
    final debt = tonight.debtMinutes > 0
        ? l10n.wtTonightDebt(durationText(l10n, tonight.debtMinutes))
        : l10n.wtTonightNoDebt;
    return StatsCard(
      key: const Key('wellness_tonight'),
      padding: const EdgeInsets.all(14),
      onTap: () {
        ref
            .read(wellnessDayChoiceProvider.notifier)
            .select(ref.read(wellnessTodayProvider));
        context.go(sleepRoute);
      },
      child: Row(
        children: [
          DayBadge(icon: Icons.bedtime_rounded, color: c.pu, tint: c.pul),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.wtTonight,
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
                Text(
                  bedtime == null
                      ? l10n.wtNeedTonight(needed)
                      : l10n.wtInBedBy(minuteClockText(context, bedtime)),
                  key: const Key('wellness_tonight_title'),
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
                Text(
                  bedtime == null
                      ? debt
                      : '${l10n.wtTonightFor(needed)} · $debt',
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

/// This week (3.2, 6): seven days, each with its Readiness dot and hours
/// asleep. A tap opens the Wellness trends on their 7-day range (part 4).
class WellnessWeekCard extends ConsumerWidget {
  const WellnessWeekCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final week = ref.watch(wellnessWeekProvider);
    final hours = NumberFormat('0.0', l10n.localeName);
    return StatsCard(
      key: const Key('wellness_week'),
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      onTap: () {
        ref.read(trendSpanProvider.notifier).select(TrendSpan.week);
        context.go(wellnessRoute);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(l10n.wtWeek, style: AppText.cardTitle.copyWith(color: c.tx)),
              const Spacer(),
              Icon(Icons.chevron_right_rounded, color: c.li),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final night in week)
                Expanded(
                  child: _WeekDay(night: night, hours: hours),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(l10n.wtWeekKey, style: AppText.caption.copyWith(color: c.mu)),
        ],
      ),
    );
  }
}

class _WeekDay extends StatelessWidget {
  const _WeekDay({required this.night, required this.hours});

  final WeekNight night;
  final NumberFormat hours;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final band = night.band;
    final asleep = night.asleepMinutes;
    final letter = DateFormat.E(l10n.localeName).format(night.day.at(12, 0));
    return Column(
      children: [
        Text(
          letter.characters.first,
          style: AppText.caption.copyWith(color: c.mu),
        ),
        const SizedBox(height: 6),
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: band == null ? null : readinessColors(c, band).$1,
            border: band == null ? Border.all(color: c.bds, width: 1.5) : null,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          asleep == null ? '–' : hours.format(asleep / 60),
          style: AppText.caption.copyWith(
            color: c.tx,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// T4 (3.4): without a health source, what connecting adds; *Not now*
/// puts it away for [connectSnoozeDays] days.
class ConnectDayCard extends ConsumerWidget {
  const ConnectDayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final store = healthStoreName(l10n);
    return DecoratedBox(
      key: const Key('wellness_connect'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: c.bds),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.watch_rounded, color: c.acd, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.wtConnectTitle,
                    style: AppText.cardTitleSm.copyWith(color: c.tx),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.wtConnectBody(store),
                    style: AppText.secondary.copyWith(color: c.mu),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      FilledButton(
                        key: const Key('wellness_connect_now'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 40),
                        ),
                        onPressed: () => connectHealthForWellness(ref),
                        child: Text(l10n.wtConnect),
                      ),
                      TextButton(
                        key: const Key('wellness_connect_not_now'),
                        onPressed: () => _notNow(ref),
                        child: Text(l10n.wtNotNow),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _notNow(WidgetRef ref) => ref
      .read(prefsProvider.notifier)
      .set(
        WellnessPrefs.keyConnectNotNow,
        ref.read(wellnessTodayProvider).toIso(),
      );
}
