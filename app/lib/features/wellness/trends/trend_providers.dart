import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/prefs_provider.dart';
import '../../../data/wellness/check_in_providers.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../domain/wellness/biomarker_trend.dart';
import '../../../domain/wellness/biomarkers.dart';
import '../../../domain/wellness/sleep_timing.dart';
import '../../../domain/wellness/strain.dart';
import '../../../domain/wellness/wellness_history.dart';
import '../../../domain/wellness/wellness_trends.dart';
import '../biomarkers/biomarker_providers.dart';
import '../readiness/readiness_providers.dart';
import '../sleep/sleep_providers.dart';
import '../wellness_providers.dart';

/// The range the Wellness trends show (docs/APP_FOCUS.md part 4, 1); 30
/// days to begin with. Kept while the app runs, not stored.
class TrendSpanChoice extends Notifier<TrendSpan> {
  @override
  TrendSpan build() => TrendSpan.month;

  void select(TrendSpan span) => state = span;
}

final trendSpanProvider = NotifierProvider<TrendSpanChoice, TrendSpan>(
  TrendSpanChoice.new,
);

/// The days with a stored day or a check-in, oldest first.
final _dataDaysProvider = Provider<List<CalendarDay>>((ref) {
  final inputs = ref.watch(sleepInputsProvider);
  return {...inputs.days.keys, ...inputs.checkIns.keys}.toList()..sort();
});

/// Readiness of every day with data, up to today.
final _readinessScoresProvider = Provider<Map<CalendarDay, double>>((ref) {
  final history = ref.watch(readinessHistoryProvider);
  final today = ref.watch(wellnessTodayProvider);
  return {
    for (final day in ref.watch(_dataDaysProvider))
      if (!day.isAfter(today))
        if (history.scoreOn(day) case final score?) day: score.toDouble(),
  };
});

/// Sleep scores of every day with data, up to today.
final _sleepScoresProvider = Provider<Map<CalendarDay, double>>((ref) {
  final history = ref.watch(readinessHistoryProvider);
  final today = ref.watch(wellnessTodayProvider);
  return {
    for (final day in ref.watch(_dataDaysProvider))
      if (!day.isAfter(today))
        if (history.sleepOn(day).score case final score?) day: score.toDouble(),
  };
});

/// Strain of every day the log has load on.
final _strainsProvider = Provider<Map<CalendarDay, double>>((ref) {
  final loads = ref.watch(dayLoadsProvider);
  return {
    for (final day in loads.keys)
      if (dayStrainOf(loads, day).shown case final strain when strain > 0)
        day: strain.toDouble(),
  };
});

/// Readiness over the range, with its normal band.
final readinessTrendProvider = Provider<DayTrend>(
  (ref) => dayTrendOf(
    ref.watch(_readinessScoresProvider),
    ref.watch(wellnessTodayProvider),
    ref.watch(trendSpanProvider),
    band: true,
  ),
);

/// The Sleep score over the range, with its normal band.
final sleepScoreTrendProvider = Provider<DayTrend>(
  (ref) => dayTrendOf(
    ref.watch(_sleepScoresProvider),
    ref.watch(wellnessTodayProvider),
    ref.watch(trendSpanProvider),
    band: true,
  ),
);

/// Strain over the range: the days with training.
final strainTrendProvider = Provider<DayTrend>(
  (ref) => dayTrendOf(
    ref.watch(_strainsProvider),
    ref.watch(wellnessTodayProvider),
    ref.watch(trendSpanProvider),
  ),
);

/// Bedtime, wake time and the sleep bank over the range.
final sleepTimingProvider = Provider<SleepTiming>(
  (ref) => sleepTimingOf(
    ref.watch(sleepInputsProvider),
    ref.watch(wellnessTodayProvider),
    ref.watch(trendSpanProvider),
  ),
);

/// The check-in's lines over the range.
final checkInTrendsProvider = Provider<CheckInTrends>(
  (ref) => checkInTrendsOf(
    ref.watch(checkInsProvider).value ?? const [],
    ref.watch(wellnessTodayProvider),
    ref.watch(trendSpanProvider),
  ),
);

/// Today's biomarker tiles without body weight, which has its own row.
final trendTilesProvider = Provider((ref) {
  final today = ref.watch(wellnessTodayProvider);
  return [
    for (final tile in ref.watch(biomarkerTilesProvider(today)))
      if (tile.marker != Biomarker.bodyWeight) tile,
  ];
});

/// The past days of the range, newest first.
final pastDaysProvider = Provider<List<PastDay>>((ref) {
  final history = ref.watch(readinessHistoryProvider);
  final checkIns = ref.watch(sleepInputsProvider).checkIns;
  final days = ref.watch(_dataDaysProvider);
  return pastDaysOf(
    today: ref.watch(wellnessTodayProvider),
    span: ref.watch(trendSpanProvider),
    firstDay: days.isEmpty ? null : days.first,
    readinessOf: history.scoreOn,
    sleepOf: (day) => history.sleepOn(day).score,
    checkedIn: checkIns.containsKey,
  );
});

/// The rows the trends show (part 4), from the switches and the data.
final trendRowsProvider = Provider<List<TrendRow>>((ref) {
  final prefs = ref.watch(prefsProvider).value;
  if (prefs == null) return const [];
  final today = ref.watch(wellnessTodayProvider);
  final days = ref.watch(_dataDaysProvider);
  return trendRowsOf(
    prefs.wellness,
    TrendData(
      readiness: ref.watch(_readinessScoresProvider).isNotEmpty,
      sleepScore: ref.watch(_sleepScoresProvider).isNotEmpty,
      strain: ref.watch(_strainsProvider).isNotEmpty,
      nights:
          ref.watch(sleepTimingProvider).nights.isNotEmpty ||
          ref
              .watch(biomarkerTilesProvider(today))
              .any((tile) => tile.marker == Biomarker.timeAsleep),
      checkIns: ref.watch(checkInsProvider).value?.isNotEmpty ?? false,
      biomarkers: ref.watch(trendTilesProvider).isNotEmpty,
      sessions: ref.watch(logStartProvider) != null,
      pastDays: days.isNotEmpty && days.first.isBefore(today),
    ),
  );
});
