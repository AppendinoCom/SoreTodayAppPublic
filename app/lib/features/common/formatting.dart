import 'package:intl/intl.dart';

import '../../domain/model/planned_set.dart';
import '../../domain/model/workout.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';

/// `82.5` as the locale writes it, without trailing zeros.
String formatNumber(num value, String locale) =>
    NumberFormat('#.##', locale).format(value);

/// [line] with every number held to its word, so that where the line wraps
/// no `RIR` ends it with its number below: `RIR 3`, `72.5 kg`, `75% 1RM`,
/// `3 × 8-10`. A range stays whole too: `RIR 1–2` would break after its dash.
String unbroken(String line) =>
    line.replaceAll(_numberGap, '\u00a0').replaceAll(_rangeDash, '–\u2060');

final _rangeDash = RegExp(r'(?<=\d)–(?=\d)');

final _numberGap = RegExp(
  r'(?<=\b(RIR|RPE)) | (?=(kg|lb|km|mi|m|min|s|h|1RM)\b)|(?<=×) | (?=×)',
);

/// A number as typed, with a decimal comma or point.
num? parseNumber(String text) {
  final value = num.tryParse(text.trim().replaceAll(',', '.'));
  return value == null || value.isNaN || value.isInfinite ? null : value;
}

/// A day by its weekday: `Wednesday 9 Dec`, `Mittwoch, 9. Dezember`;
/// [long] writes the month out in English too.
DateFormat weekdayFormat(String locale, {bool long = false}) => locale == 'en'
    ? DateFormat(long ? 'EEEE d MMMM' : 'EEEE d MMM', locale)
    : DateFormat.MMMMEEEEd(locale);

/// A week by its first and last day: `7`, `13 Dec`. The first day goes
/// without its month [inOneMonth], except where the month comes first.
(DateFormat, DateFormat) weekFormats(
  String locale, {
  required bool inOneMonth,
}) {
  final full = locale == 'en'
      ? DateFormat('d MMM', locale)
      : DateFormat.MMMd(locale);
  final monthFirst = const {'zh', 'ja', 'ko'}.contains(locale);
  return (inOneMonth && !monthFirst ? DateFormat('d', locale) : full, full);
}

String formatDay(DateTime moment, String locale) =>
    DateFormat.MMMd(locale).format(moment.toLocal());

/// The short tag of a set in a list: `W`, `1`, `2`, `D`...
String setTag(SetType type, int index) => switch (type) {
  SetType.warmup => 'W',
  SetType.working => '${index + 1}',
  SetType.drop => 'D',
  SetType.partial => 'P',
  SetType.hold => 'H',
  SetType.myoRep => 'M',
  SetType.extension => '+',
};

String setTypeName(AppLocalizations l10n, SetType type) => switch (type) {
  SetType.warmup => l10n.setTypeWarmup,
  SetType.working => l10n.columnSet,
  SetType.drop => l10n.setTypeDrop,
  SetType.partial => l10n.setTypePartial,
  SetType.hold => l10n.setTypeHold,
  SetType.myoRep => l10n.setTypeMyoRep,
  SetType.extension => l10n.setTypeExtension,
};

/// What a planned set asks for: `8-10 · RIR 1`, `-25% · 6-8`...
String describeTarget(AppLocalizations l10n, PlannedSet set) {
  final locale = l10n.localeName;
  return [
    ?set.weightChange,
    if (set.reps case final reps?) l10n.plan(reps.label),
    if (set.rir != null) l10n.rirTarget(formatNumber(set.rir!, locale)),
    if (set.holdSeconds != null) l10n.holdSeconds(set.holdSeconds!),
    ?set.intensity,
    ?set.tempo,
  ].join(' · ');
}

/// What was done in a set: `82,5 × 8 · RIR 1`.
String describeLogged(AppLocalizations l10n, LoggedSet set) {
  final locale = l10n.localeName;
  final weight =
      set.weightText ??
      (set.weight == null ? null : formatNumber(set.weight!, locale));
  return [
    [?weight, ?set.reps?.toString()].join(' × '),
    if (set.rir != null) l10n.rirTarget(formatNumber(set.rir!, locale)),
  ].where((part) => part.isNotEmpty).join(' · ');
}
