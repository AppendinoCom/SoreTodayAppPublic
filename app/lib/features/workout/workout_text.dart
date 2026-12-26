import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/model/planned_set.dart';
import '../../domain/model/slot.dart';
import '../../domain/plan/slot_summary.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/model/workout.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/cardio_text.dart';
import '../common/sentence_case.dart';
import '../common/unit_text.dart';
import 'cardio/cardio_plan_text.dart';
import '../common/effort_text.dart';
import '../common/formatting.dart';
import '../common/percent_text.dart';

/// The short label of a set on its row: `W1`, `1`, `D1`, `LP`, `M1`, `SH`,
/// `+1`. Partials and holds, usually one of a kind, are numbered only when
/// there are [ofType] several.
String setLabel(SetType type, int index, {int ofType = 1}) {
  final number = '${index + 1}';
  return switch (type) {
    SetType.warmup => 'W$number',
    SetType.working => number,
    SetType.drop => 'D$number',
    SetType.partial => ofType > 1 ? 'LP$number' : 'LP',
    SetType.hold => ofType > 1 ? 'SH$number' : 'SH',
    SetType.myoRep => 'M$number',
    SetType.extension => '+$number',
  };
}

/// The colour that tells a kind of set apart.
Color setTypeColor(BuildContext context, SetType type) {
  final c = context.c;
  final sets = Theme.of(context).extension<SetColors>()!;
  return switch (type) {
    SetType.warmup => sets.warmup,
    SetType.working => sets.working,
    SetType.drop => c.rd,
    SetType.partial => c.bl,
    SetType.hold => c.ex,
    SetType.myoRep || SetType.extension => sets.extension,
  };
}

/// `1:05`, `12:30`.
String formatClock(Duration time) {
  final seconds = time.inSeconds;
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

/// `48 min`, `1 h 05 min`.
String formatWorkoutTime(AppLocalizations l10n, Duration time) {
  final minutes = time.inMinutes;
  return minutes < 60
      ? l10n.minutesShort(minutes)
      : l10n.hoursMinutesShort(
          minutes ~/ 60,
          (minutes % 60).toString().padLeft(2, '0'),
        );
}

/// A planned rest as the timer would show it: `45 s`, `2 min`, `1:30 min`.
String formatRest(AppLocalizations l10n, int seconds) {
  if (seconds < 60) return l10n.secondsShort(seconds);
  return seconds % 60 == 0
      ? l10n.minutesShort(seconds ~/ 60)
      : l10n.minutesClock(formatClock(Duration(seconds: seconds)));
}

/// A stored weight as the lifter reads it, in their unit.
String formatWeight(num kilograms, WeightUnit unit, String locale) =>
    formatNumber(unit.fromKg(kilograms), locale);

/// A rep target worth showing. Imported plans say `N/A` where a set has
/// none, as on a timed hang.
String? repsLabel(String? label) {
  final text = label?.trim() ?? '';
  return text.isEmpty || text.toLowerCase() == 'n/a' ? null : text;
}

/// What a set's row asks for in a few words: `6-8 · RIR 0`,
/// `8-10 · light`, `to failure`, `30 s`, `20:00 · 5 km`. Effort reads on
/// [scale], a distance in [distance]. With [effortIsLimit] (an intro or a
/// deload week) the effort reads as a limit: `6-8 · RIR 3+`.
String targetLabel(
  AppLocalizations l10n,
  PlannedSet set, {
  EffortScale scale = EffortScale.rir,
  DistanceUnit distance = DistanceUnit.km,
  bool effortIsLimit = false,
}) {
  final reps = repsLabel(set.reps?.label);
  return [
    if (reps != null) l10n.plan(reps),
    if (reps == null && set.holdSeconds != null)
      l10n.secondsShort(set.holdSeconds!),
    if (set.seconds != null) formatStopwatch(set.seconds!),
    if (set.meters != null)
      formatDistance(set.meters!, distance, l10n.localeName),
    if (set.rir != null)
      effortIsLimit
          ? effortLimitLabel(l10n, scale, set.rir!)
          : effortLabel(l10n, scale, set.rir!),
    if (set.intensity != null) _intensity(l10n, set.intensity!),
  ].join(' · ');
}

/// The rest of what the plan says about a set, for the line under its
/// row: `-25 % weight · partials in the stretched position · tempo 3-1-1-0`.
/// A percentage of the one-rep max comes first, as [percent] says it.
String setDetails(
  AppLocalizations l10n,
  PlannedSet set, {
  PercentText? percent,
}) => [
  if (set.percent case final share?)
    percent?.call(share) ?? percentText(l10n, share),
  if (set.weightChange != null) l10n.weightChangeHint(set.weightChange!),
  if (set.rom != null) _rom(l10n, set.rom!),
  if (set.holdSeconds != null)
    set.holdPosition == null
        ? l10n.holdSeconds(set.holdSeconds!)
        : l10n.holdSecondsIn(
            set.holdSeconds!,
            _position(l10n, set.holdPosition!),
          ),
  if (set.tempo != null) l10n.tempoHint(set.tempo!),
  ?set.positionChange,
  if (set.technique != null) _words(set.technique!),
].where((part) => part.isNotEmpty).join(' · ');

String _intensity(AppLocalizations l10n, String intensity) =>
    switch (intensity) {
      emptyBar => l10n.warmupEmptyBar,
      'light' => l10n.effortLight,
      'moderate' => l10n.effortModerate,
      'heavy' => l10n.effortHeavy,
      _ => intensity,
    };

String _rom(AppLocalizations l10n, String rom) => switch (rom) {
  'partial-stretched' => l10n.romPartialStretched,
  'partial-shortened' => l10n.romPartialShortened,
  'full' => l10n.romFull,
  _ => _words(rom),
};

String _position(AppLocalizations l10n, String position) => switch (position) {
  'stretched' => l10n.positionStretched,
  'shortened' || 'contracted' => l10n.positionContracted,
  _ => _words(position),
};

/// `integrated-partials` as words.
String _words(String tag) => tag.replaceAll(RegExp('[-_]'), ' ');

/// A slot's plan in one line: `3 × 6-8 · RIR 0-1 · drop set`, or on the
/// RPE [scale] `3 × 6-8 · RPE 9-10`, with a percentage of the one-rep max
/// as [percent] says it. A slot logged by distance names the time and
/// distance of its first working set: `1 set · 20:00 · 5 km`.
String planSummary(
  AppLocalizations l10n,
  Slot slot, {
  PercentText? percent,
  EffortScale scale = EffortScale.rir,
  DistanceUnit distance = DistanceUnit.km,
}) {
  // A structured cardio session reads by its blocks, never as sets.
  if (slot.inputMode == SetInputMode.distance) {
    if (cardioPlanLine(l10n, slot.sets, distance) case final line?) {
      return line;
    }
  }
  final summary = SlotSummary.of(slot);
  final reps = [for (final label in summary.repLabels) ?repsLabel(label)]
      .map(l10n.plan)
      .join(', ');
  final rirMin = summary.rirMin, rirMax = summary.rirMax;
  final first = slot.inputMode == SetInputMode.distance
      ? slot.sets.where((set) => set.type == SetType.working).firstOrNull
      : null;
  return [
    if (summary.workingCount > 0)
      reps.isEmpty
          ? l10n.setCount(summary.workingCount)
          : l10n.setsTimesReps(summary.workingCount, reps),
    if (first?.seconds case final seconds?) formatStopwatch(seconds),
    if (first?.meters case final meters?)
      formatDistance(meters, distance, l10n.localeName),
    if (summary.percent case final share?)
      percent?.call(share) ?? percentText(l10n, share),
    if (rirMin != null && rirMax != null)
      effortRangeLabel(l10n, scale, rirMin, rirMax),
    for (final type in summary.extensions)
      l10n.inSentence(setTypeName(l10n, type)),
  ].join(' · ');
}

/// What a kind of set is called over its group of rows.
String setSectionName(AppLocalizations l10n, SetType type) => switch (type) {
  SetType.warmup => l10n.sectionWarmup,
  SetType.working => l10n.sectionWorking,
  _ => setTypeName(l10n, type),
};

/// The column head of the load, by how the exercise is logged.
String loadColumnName(
  AppLocalizations l10n,
  SetInputMode mode,
  WeightUnit unit,
) => switch (mode) {
  SetInputMode.numeric => unit.shownIn(l10n.localeName),
  SetInputMode.text || SetInputMode.choice => l10n.columnWeightText,
  SetInputMode.time => l10n.columnSeconds,
  SetInputMode.distance => l10n.columnTime,
};

/// The head of the weight column: the lifter's unit, `+kg` for a
/// bodyweight exercise (what is typed is added weight), or what the
/// column holds for other input modes.
String weightColumnName(
  AppLocalizations l10n,
  SetInputMode mode,
  WeightUnit unit, {
  bool isBodyweight = false,
}) => isBodyweight && mode == SetInputMode.numeric
    ? l10n.columnAddedWeight(unit.shownIn(l10n.localeName))
    : loadColumnName(l10n, mode, unit);

/// The load of a bodyweight exercise: `BW` with no added weight, `BW +10`
/// (`BW +10 kg` [withUnit]) with some.
String bodyweightLoadLabel(
  AppLocalizations l10n,
  num? weight,
  WeightUnit unit, {
  bool withUnit = false,
}) {
  if (weight == null || weight <= 0) return l10n.bodyweightLoad;
  final load = formatWeight(weight, unit, l10n.localeName);
  return l10n.bodyweightPlus(
    withUnit ? '$load ${unit.shownIn(l10n.localeName)}' : load,
  );
}

/// What was done in a set, in the lifter's unit: `82,5 × 8`,
/// `red band × 12`, `45 s`, `60 · 30 s` for a hold, `25:30 · 5,2 km`;
/// `BW × 12` or `BW +10 × 8` for a bodyweight exercise ([isBodyweight]).
String doneLabel(
  AppLocalizations l10n,
  LoggedSet set,
  SetInputMode mode,
  WeightUnit unit, {
  DistanceUnit distance = DistanceUnit.km,
  bool isBodyweight = false,
}) {
  final locale = l10n.localeName;
  final weight = set.weight;
  if (mode == SetInputMode.distance) {
    return cardioDone(l10n, set.seconds, set.meters, distance);
  }
  if (mode == SetInputMode.time) {
    return weight == null ? '' : l10n.secondsShort(weight.round());
  }
  final load =
      set.weightText ??
      (isBodyweight && mode == SetInputMode.numeric && set.reps != null
          ? bodyweightLoadLabel(l10n, weight, unit)
          : weight == null
          ? null
          : formatWeight(weight, unit, locale));
  final held = set.seconds;
  return [
    [?load, ?set.reps?.toString()].join(' × '),
    if (held != null) l10n.secondsShort(held),
  ].where((part) => part.isNotEmpty).join(' · ');
}
