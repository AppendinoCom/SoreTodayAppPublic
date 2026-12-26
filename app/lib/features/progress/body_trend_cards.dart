import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/prefs_provider.dart';
import '../../data/body_weight_providers.dart';
import '../../data/providers.dart';
import '../../domain/body_weight/body_weight.dart';
import '../../domain/body_weight/weight_rate.dart';
import '../../domain/health/body_trend.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../l10n/generated/app_localizations.dart';
import '../body_weight/body_weight.dart';
import '../common/formatting.dart';
import 'progress_card.dart';
import 'progress_providers.dart';

/// How fast the body weight moves a week and how far the goal weight is;
/// a tap opens the body weight.
class WeightTrendCard extends ConsumerWidget {
  const WeightTrendCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final unit = prefs.weightUnit;
    final rate = ref.watch(weightRateProvider);
    final goal = prefs.bodyWeightGoal;
    String goalLine() {
      if (goal == null) return l10n.pgWeightGoalNone;
      final left = (goal - rate!.latest.kilograms).abs();
      final weeks = rate.weeksTo(goal);
      final goalText = bodyWeightLabel(l10n, unit, goal);
      final leftText = bodyWeightLabel(l10n, unit, left);
      return weeks == null
          ? l10n.pgWeightGoalAway(goalText, leftText)
          : l10n.pgWeightGoalWeeks(goalText, leftText, weeks.ceil());
    }

    return ProgressCard(
      key: const Key('weight_trend_card'),
      title: l10n.pgWeightTitle,
      caption: l10n.pgLastFourWeeks,
      onTap: () => context.push(bodyWeightRoute),
      children: rate == null
          ? [ProgressEmpty(_noRateText(ref, l10n, unit))]
          : [
              const SizedBox(height: 10),
              Text(
                l10n.pgWeightRate(
                  weightChangeLabel(l10n, unit, rate.kilogramsPerWeek),
                ),
                style: AppText.detailTitle.copyWith(color: c.tx, fontSize: 22),
              ),
              const SizedBox(height: 2),
              Text(
                '${bodyWeightLabel(l10n, unit, rate.latest.kilograms)} · '
                '${l10n.pgWeightBasis(rate.weighIns, rate.days)}',
                style: AppText.caption.copyWith(color: c.mu),
              ),
              const SizedBox(height: 6),
              Text(goalLine(), style: AppText.secondary.copyWith(color: c.tx)),
            ],
    );
  }
}

/// The latest body fat and its change over the last three months, only
/// from the lifter's own measurements (typed or from Apple Health); never
/// an estimate, and never a change since a reading years ago.
class BodyFatCard extends ConsumerWidget {
  const BodyFatCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final today = CalendarDay.of(ref.watch(clockProvider)());
    final trend = bodyTrend(ref.watch(bodyFatProvider), today: today);
    final locale = l10n.localeName;
    String percent(double value) =>
        l10n.pgFatValue(formatNumber((value * 10).round() / 10, locale));
    return ProgressCard(
      key: const Key('body_fat_card'),
      title: l10n.pgFatTitle,
      caption: l10n.pgLastThreeMonths,
      onTap: () => context.push(bodyWeightRoute),
      children: trend == null
          ? [ProgressEmpty(l10n.pgFatEmpty)]
          : [
              const SizedBox(height: 10),
              Text(
                percent(trend.latest.value),
                style: AppText.detailTitle.copyWith(color: c.tx, fontSize: 22),
              ),
              const SizedBox(height: 2),
              Text(
                _fatChangeText(l10n, trend, today),
                style: AppText.caption.copyWith(color: c.mu),
              ),
            ],
    );
  }
}

String _fatChangeText(
  AppLocalizations l10n,
  BodyTrend trend,
  CalendarDay today,
) {
  final change = trend.change;
  if (!trend.isRecent) {
    return l10n.pgFatNoneRecent(weighInDay(l10n, trend.latest.day, today));
  }
  if (change == null) return l10n.pgFatOneRecent;
  return l10n.pgFatChange(
    _signed(change, l10n.localeName),
    weighInDay(l10n, trend.first.day, today),
  );
}

/// Why the weight trend has no rate: no weigh-in in its four weeks (the
/// latest is older) or too few of them.
String _noRateText(WidgetRef ref, AppLocalizations l10n, WeightUnit unit) {
  final weighIns = ref.watch(weighInsProvider).value ?? const <WeighIn>[];
  final today = CalendarDay.of(ref.watch(clockProvider)());
  final latest = sortedByDay(weighIns).lastOrNull;
  return switch (weightRateGap(weighIns, today: today)) {
    WeightRateGap.noneRecent when latest != null => l10n.pgWeightNoneRecent(
      bodyWeightLabel(l10n, unit, latest.kilograms),
      weighInDay(l10n, latest.day, today),
    ),
    _ => l10n.pgWeightEmpty,
  };
}

String _signed(double points, String locale) {
  final rounded = (points * 10).round() / 10;
  final sign = rounded > 0 ? '+' : (rounded < 0 ? '−' : '±');
  return '$sign${formatNumber(rounded.abs(), locale)}';
}
