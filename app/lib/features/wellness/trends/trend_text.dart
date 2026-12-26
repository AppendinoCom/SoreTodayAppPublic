import 'package:intl/intl.dart' show NumberFormat;

import '../../../domain/wellness/biomarker_trend.dart';
import '../../../domain/wellness/sleep_need.dart';
import '../../../domain/wellness/wellness_trends.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../wellness_text.dart';

/// The name of a range on its picker: *7 days* … *6 months*.
String trendSpanName(AppLocalizations l10n, TrendSpan span) => switch (span) {
  TrendSpan.week => l10n.bmSpanDays(7),
  TrendSpan.month => l10n.bmSpanDays(30),
  TrendSpan.quarter => l10n.bmSpanDays(90),
  TrendSpan.halfYear => l10n.bmSpanMonths(6),
};

/// *30-day average*, *6-month average*.
String trendAverageName(AppLocalizations l10n, TrendSpan span) =>
    span == TrendSpan.halfYear
    ? l10n.wtrAverageMonths(6)
    : l10n.wtrAverageDays(span.days);

/// The line under a score's number: its normal band, or why there is no
/// line yet.
String? trendNote(AppLocalizations l10n, DayTrend trend) {
  if (trend.stats == null) return l10n.wtrNoneInRange;
  if (!trend.hasLine) return l10n.wtrOneDay;
  final normal = trend.normal;
  if (normal == null) return null;
  return l10n.wtrNormal(normal.low.round(), normal.high.round());
}

/// The sleep bank in a few words: *Bank 1 h 40 min short*.
String bankText(AppLocalizations l10n, SleepBank bank) {
  final minutes = bank.balance.round();
  if (minutes == 0) return l10n.wtrBankEven;
  final time = durationText(l10n, minutes.abs());
  return minutes < 0 ? l10n.wtrBankShort(time) : l10n.wtrBankAhead(time);
}

/// One decimal for a check-in answer's average.
String answerAverage(AppLocalizations l10n, double value) =>
    NumberFormat('0.0', l10n.localeName).format(value);
