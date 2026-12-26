import 'package:intl/intl.dart';

import '../../domain/model/planned_set.dart';
import '../../domain/model/program.dart';
import '../../domain/model/routine.dart';
import '../../domain/model/workout.dart';
import '../../domain/plan/day_estimate.dart';
import '../../domain/plan/day_range.dart';
import '../../domain/plan/set_runs.dart';
import '../../domain/plan/slot_summary.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/cardio_text.dart';
import '../common/effort_text.dart';
import '../common/formatting.dart';
import '../common/percent_text.dart';

/// A slot's plan in one line: `2 warm-ups · 3 × 8-10 · RIR 1 · Drop set`,
/// the effort on [scale], a percentage of the one-rep max as [percent]
/// says it.
String describeSlot(
  AppLocalizations l10n,
  SlotSummary summary, {
  PercentText? percent,
  EffortScale scale = EffortScale.rir,
}) {
  final min = summary.rirMin, max = summary.rirMax;
  return [
    if (summary.warmupCount > 0) l10n.warmupCount(summary.warmupCount),
    if (summary.workingCount > 0)
      summary.repLabels.isEmpty
          ? l10n.setCount(summary.workingCount)
          : l10n.setsTimesReps(
              summary.workingCount,
              summary.repLabels.map(l10n.plan).join(' / '),
            ),
    if (summary.percent case final share?)
      percent?.call(share) ?? percentText(l10n, share),
    if (min != null && max != null) _effortRange(l10n, scale, min, max),
    for (final type in summary.extensions) setTypeName(l10n, type),
    if (summary.band case final band?) l10n.bandTargetSummary(band),
  ].join(' · ');
}

/// `RIR 1–2`, `RPE 8–9`: a range with an en dash, low end first.
String _effortRange(
  AppLocalizations l10n,
  EffortScale scale,
  num rirMin,
  num rirMax,
) {
  final (low, high) = scale.range(rirMin, rirMax);
  final locale = l10n.localeName;
  return effortText(
    l10n,
    scale,
    low == high
        ? formatNumber(low, locale)
        : '${formatNumber(low, locale)}–${formatNumber(high, locale)}',
  );
}

/// A day at a glance: `8 exercises · 24 sets · ≈ 65 min`; one of cardio
/// alone has no sets to count.
String describeDay(AppLocalizations l10n, Routine day) => [
  l10n.exerciseCount(day.slots.length),
  if (countWorkSets(day) case final sets when sets > 0) l10n.setCount(sets),
  l10n.aboutMinutes(estimateDayMinutes(day)),
].join(' · ');

/// What the weeks of a plan are called: `cycle` where one takes ten days,
/// not seven (see [cycleDaysOf]), else `week`. The messages that name a
/// week of a plan or a run of it take this as their `unit`; next to cycles
/// a run through the whole program is a run, not a cycle.
String planUnitOf(Program? program) =>
    planUnit(isCycle: program != null && cycleDaysOf(program) != null);

/// As [planUnitOf], where it is known what the plan counts in.
String planUnit({required bool isCycle}) => isCycle ? 'cycle' : 'week';

/// `10 weeks`, or `10 cycles of 10 days` where a week of the plan is not a
/// calendar week.
String planLengthText(AppLocalizations l10n, int weeks, {int? cycleDays}) =>
    cycleDays == null
    ? l10n.weekCount(weeks)
    : l10n.cycleCount(weeks, cycleDays);

/// `4 days a week`, or `5–6 days a week` where the weeks differ.
String daysPerWeekText(AppLocalizations l10n, DayRange days) => days.isRange
    ? l10n.bpDaysPerWeekRange(days.fewest, days.most)
    : l10n.bpDaysPerWeek(days.fewest);

/// `4 training days`, or `5–6 training days` where the weeks differ.
String trainingDaysText(AppLocalizations l10n, DayRange days) => days.isRange
    ? l10n.trainingDayRange(days.fewest, days.most)
    : l10n.trainingDayCount(days.fewest);

/// A rest as the lifter reads it: `45 s`, `2 min`, `1:30 min`.
String formatRest(AppLocalizations l10n, int seconds) {
  if (seconds < 60) return l10n.restSeconds(seconds);
  final minutes = seconds ~/ 60, rest = seconds % 60;
  return l10n.restMinutes(
    rest == 0 ? '$minutes' : '$minutes:${rest.toString().padLeft(2, '0')}',
  );
}

/// A time spent training: `48 min`, `1 h 05 min`.
String formatDuration(AppLocalizations l10n, Duration duration) {
  final hours = duration.inHours, minutes = duration.inMinutes % 60;
  return hours == 0
      ? l10n.durationMinutes(minutes)
      : l10n.durationHours(hours, minutes.toString().padLeft(2, '0'));
}

String _warmupLoad(AppLocalizations l10n, String intensity) =>
    switch (intensity) {
      emptyBar => l10n.warmupEmptyBar,
      'light' => l10n.intensityLight,
      'moderate' => l10n.intensityModerate,
      'heavy' => l10n.intensityHeavy,
      _ => intensity,
    };

/// `partial-stretched` as words.
String _words(String tag) => tag.replaceAll(RegExp('[-_]'), ' ');

/// A run of planned sets in one line:
/// `2 × 6-8 · RIR 1 · rest 3 min`, `1 × to failure · −25% · 30 s hold`,
/// `1 set · 20:00 · 5 km`. [showRest] leaves the rest out where the slot
/// words it itself. Effort reads on [scale], a distance in [distance], a
/// percentage of the one-rep max as [percent] says it.
String describeSetRun(
  AppLocalizations l10n,
  SetRun run, {
  PercentText? percent,
  bool showRest = true,
  EffortScale scale = EffortScale.rir,
  DistanceUnit distance = DistanceUnit.km,
}) {
  final set = run.set;
  final reps = set.reps?.label;
  return [
    reps == null
        ? l10n.setCount(run.count)
        : l10n.setsTimesReps(run.count, l10n.plan(reps)),
    if (set.percent case final share?)
      percent?.call(share) ?? percentText(l10n, share),
    ?set.weightChange?.replaceFirst('-', '−'),
    if (set.seconds != null) formatStopwatch(set.seconds!),
    if (set.meters != null)
      formatDistance(set.meters!, distance, l10n.localeName),
    if (set.rir != null) effortLabel(l10n, scale, set.rir!),
    if (set.intensity != null) _warmupLoad(l10n, set.intensity!),
    if (set.holdSeconds != null) l10n.holdSeconds(set.holdSeconds!),
    ?set.holdPosition,
    if (set.rom != null) _words(set.rom!),
    if (set.tempo != null) l10n.tempoLabel(set.tempo!),
    ?set.positionChange,
    if (set.allowExtraSets ?? false) l10n.extraSetsAllowed,
    if (showRest && (set.restSeconds ?? 0) > 0)
      l10n.planRest(formatRest(l10n, set.restSeconds!)),
  ].join(' · ');
}

/// What was done in a set, in the lifter's unit: `82,5 × 8`; a set with a
/// distance as `25:30 · 5,2 km`.
String formatLoggedSet(
  AppLocalizations l10n,
  LoggedSet set,
  WeightUnit unit, {
  DistanceUnit distance = DistanceUnit.km,
}) {
  if (set.meters != null) {
    return cardioDone(l10n, set.seconds, set.meters, distance);
  }
  final weight =
      set.weightText ??
      (set.weight == null
          ? null
          : formatNumber(unit.fromKg(set.weight!), l10n.localeName));
  return [?weight, ?set.reps?.toString()].join(' × ');
}

/// `Mon`, `Tue`... for a weekday counted from Monday = 1.
String weekdayShort(int weekday, String locale) =>
    DateFormat.E(locale).format(DateTime.utc(2024, 1, weekday));

/// `1–3, 5` for weeks 1, 2, 3 and 5.
String weekRanges(List<int> weeks) {
  final parts = <String>[];
  var start = weeks.first, end = weeks.first;
  void close() => parts.add(start == end ? '$start' : '$start–$end');
  for (final week in weeks.skip(1)) {
    if (week == end + 1) {
      end = week;
      continue;
    }
    close();
    start = end = week;
  }
  close();
  return parts.join(', ');
}
