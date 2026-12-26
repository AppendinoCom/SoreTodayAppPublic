import 'package:intl/intl.dart';

import '../../domain/body_weight/body_weight.dart';
import '../../domain/body_weight/chart_range.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/unit_text.dart';

/// [kilograms] in the lifter's unit, to one decimal: `82.4`.
String bodyWeightNumber(
  AppLocalizations l10n,
  WeightUnit unit,
  num kilograms,
) => NumberFormat('0.0', l10n.localeName).format(unit.fromKg(kilograms));

/// [kilograms] in the lifter's unit with the unit: `82.4 kg`.
String bodyWeightLabel(AppLocalizations l10n, WeightUnit unit, num kilograms) =>
    '${bodyWeightNumber(l10n, unit, kilograms)} ${unit.shownIn(l10n.localeName)}';

/// A change with its sign: `+0.6 kg`, `−1.2 lb`, `±0 kg`.
String weightChangeLabel(AppLocalizations l10n, WeightUnit unit, double kg) {
  if (kg.abs() < weightChangeTolerance) {
    return '±0 ${unit.shownIn(l10n.localeName)}';
  }
  final number = bodyWeightNumber(l10n, unit, kg.abs());
  return '${kg > 0 ? '+' : '−'}$number ${unit.shownIn(l10n.localeName)}';
}

/// `5 Dec`, `Today`, `Yesterday` as the lifter reads a weigh-in's day.
String weighInDay(AppLocalizations l10n, CalendarDay day, CalendarDay today) {
  if (day == today) return l10n.bodyToday;
  if (day == today.addDays(-1)) return l10n.bodyYesterday;
  final format = day.year == today.year
      ? DateFormat.MMMd(l10n.localeName)
      : DateFormat.yMMMd(l10n.localeName);
  return format.format(day.at(12, 0));
}

/// `1M`, `3M`, `6M`, `1Y`, `All`.
String chartRangeText(AppLocalizations l10n, ChartRange range) =>
    switch (range) {
      ChartRange.month => l10n.chartRange1M,
      ChartRange.threeMonths => l10n.chartRange3M,
      ChartRange.sixMonths => l10n.chartRange6M,
      ChartRange.year => l10n.chartRange1Y,
      ChartRange.all => l10n.chartRangeAll,
    };
