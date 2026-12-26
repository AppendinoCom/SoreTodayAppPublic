import '../week_plan/calendar_day.dart';
import 'readiness.dart';
import 'readiness_confidence.dart';
import 'readiness_plan.dart';
import 'workout_readiness.dart';

/// What the lifter answered to the day's offer
/// (docs/wellness/READINESS_PLAN.md §11.3, §11.8).
enum ReadinessChoice {
  /// *Keep weights*: same weights as last time, today only.
  hold,

  /// *Go lighter*, or on a cardio-only day *Make it easier*.
  lighter,

  /// *Train as planned* (*As planned* on a cardio-only day).
  asPlanned,

  /// *Move it*: the day moved with the existing day move.
  move,

  /// *Rest today*.
  rest,
}

/// The day's answer as stored in its own settings row,
/// `readinessPlan.2026-12-15` (§11.8). [level] is what was offered;
/// [band], [score] and [confidence] are the morning's, `null` on a day
/// moved over from the old `readinessChoices` list, which did not keep
/// them.
class ReadinessAnswer {
  const ReadinessAnswer({
    required this.level,
    required this.choice,
    this.restFirst = false,
    this.cardioOnly = false,
    this.band,
    this.score,
    this.confidence,
    this.auto = false,
    this.applied = false,
    this.appliedTo,
    this.at,
  });

  /// Reads a stored row; `null` when it is not an answer.
  static ReadinessAnswer? fromJson(Object? json) {
    if (json is! Map) return null;
    final level = _byName(ReadinessLevel.values, json['level']);
    final choice = _byName(ReadinessChoice.values, json['choice']);
    if (level == null || choice == null) return null;
    final score = json['score'];
    final at = json['at'];
    final appliedTo = json['appliedTo'];
    return ReadinessAnswer(
      level: level,
      choice: choice,
      restFirst: json['restFirst'] == true,
      cardioOnly: json['cardioOnly'] == true,
      band: _byName(ReadinessBand.values, json['band']),
      score: score is num ? score.round() : null,
      confidence: _byName(ReadinessConfidence.values, json['confidence']),
      auto: json['auto'] == true,
      applied: json['applied'] == true,
      appliedTo: appliedTo is String ? appliedTo : null,
      at: at is String ? DateTime.tryParse(at) : null,
    );
  }

  final ReadinessLevel level;
  final ReadinessChoice choice;

  /// The offer had *Rest today* first; with [level] it says how strong
  /// the offer was, so only a stronger one is offered again.
  final bool restFirst;

  /// The answer came from the cardio-only offer (*Easier cardio today?*):
  /// it eases the day's cardio and never cuts a lift (§11.3, §11.5).
  final bool cardioOnly;
  final ReadinessBand? band;
  final int? score;
  final ReadinessConfidence? confidence;

  /// Applied on its own (*Apply changes: On its own*), not picked.
  final bool auto;

  /// The answer reached the day's workout (*Keep weights* or *Go
  /// lighter*), so a second workout of the day is not changed as well.
  /// The workout itself carries its mark (`Workout.readiness`).
  final bool applied;

  /// The id of that workout; `null` when the device that applied the
  /// answer did not say.
  final String? appliedTo;

  /// When it was answered.
  final DateTime? at;

  /// Whether a workout used the answer up. [workoutIds] are the day's: one
  /// thrown away since gives the answer back to the next.
  bool isUsedUp(Set<String> workoutIds) =>
      applied && (appliedTo == null || workoutIds.contains(appliedTo));

  ReadinessAnswer markedApplied(String workoutId) =>
      _with(applied: true, appliedTo: workoutId);

  /// The same answer with [choice] instead, as *Undo* after the start
  /// makes it *Train as planned* (§11.3); [at] is when it changed.
  ReadinessAnswer withChoice(ReadinessChoice choice, {DateTime? at}) =>
      _with(choice: choice, auto: false, at: at);

  ReadinessAnswer _with({
    ReadinessChoice? choice,
    bool? auto,
    bool? applied,
    String? appliedTo,
    DateTime? at,
  }) => ReadinessAnswer(
    level: level,
    choice: choice ?? this.choice,
    restFirst: restFirst,
    cardioOnly: cardioOnly,
    band: band,
    score: score,
    confidence: confidence,
    auto: auto ?? this.auto,
    applied: applied ?? this.applied,
    appliedTo: appliedTo ?? this.appliedTo,
    at: at ?? this.at,
  );

  Map<String, Object?> toJson() => {
    'level': level.name,
    'choice': choice.name,
    if (restFirst) 'restFirst': true,
    if (cardioOnly) 'cardioOnly': true,
    if (band != null) 'band': band!.name,
    if (score != null) 'score': score,
    if (confidence != null) 'confidence': confidence!.name,
    'auto': auto,
    if (applied) 'applied': true,
    if (appliedTo != null) 'appliedTo': appliedTo,
    if (at != null) 'at': at!.toUtc().toIso8601String(),
  };
}

T? _byName<T extends Enum>(List<T> values, Object? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
}

/// The day's answers by day, each in its own settings row
/// ([settingsPrefix] and the day), like `exercisePreference.<id>`: two
/// devices answering on different days never overwrite each other when
/// they sync; the same day is last write wins.
class ReadinessAnswers {
  const ReadinessAnswers([this._byDay = const {}]);

  /// The answers among all stored settings, with the days of the old
  /// `readinessChoices` list ([legacy]) that have no row yet.
  factory ReadinessAnswers.fromSettings(
    Map<String, Object?> settings, {
    Object? legacy,
  }) {
    final byDay = <String, ReadinessAnswer>{};
    for (final MapEntry(:key, :value) in settings.entries) {
      if (!key.startsWith(settingsPrefix)) continue;
      final day = key.substring(settingsPrefix.length);
      final answer = ReadinessAnswer.fromJson(value);
      if (CalendarDay.tryParse(day) != null && answer != null) {
        byDay[day] = answer;
      }
    }
    if (legacy is List) {
      for (final MapEntry(:key, :value) in answersFromLowDayChoices([
        for (final entry in legacy)
          if (entry is String) entry,
      ]).entries) {
        byDay.putIfAbsent(key.toIso(), () => value);
      }
    }
    return ReadinessAnswers(byDay);
  }

  static const settingsPrefix = 'readinessPlan.';

  /// How many days of answers are kept (§11.10 `planDaysKept`).
  static const daysKept = 31;

  /// The setting that holds [day]'s answer.
  static String settingsKeyOf(CalendarDay day) =>
      '$settingsPrefix${day.toIso()}';

  final Map<String, ReadinessAnswer> _byDay;

  ReadinessAnswer? on(CalendarDay day) => _byDay[day.toIso()];

  bool get isEmpty => _byDay.isEmpty;

  /// Every row as stored: key and JSON value.
  Map<String, Object?> toSettings() => {
    for (final MapEntry(:key, :value) in _byDay.entries)
      '$settingsPrefix$key': value.toJson(),
  };

  /// The settings keys of every stored answer.
  Iterable<String> get settingsKeys =>
      _byDay.keys.map((day) => '$settingsPrefix$day');

  /// The keys of the answers older than [daysKept] days before [today],
  /// to delete.
  Iterable<String> staleKeys(CalendarDay today) {
    final from = today.addDays(-(daysKept - 1)).toIso();
    return [
      for (final day in _byDay.keys)
        if (day.compareTo(from) < 0) '$settingsPrefix$day',
    ];
  }
}

/// The days of the old `readinessChoices` list (`2026-12-15:lighter`,
/// `2026-12-15:applied`) as answers. It was only ever offered on a Low
/// day (or with body signals off), so the level is `lighter`; the band,
/// score and confidence were not kept.
Map<CalendarDay, ReadinessAnswer> answersFromLowDayChoices(
  Iterable<String> entries,
) {
  final picks = <CalendarDay, ReadinessChoice>{};
  final applied = <CalendarDay>{};
  for (final entry in entries) {
    final at = entry.indexOf(':');
    if (at < 0) continue;
    final day = CalendarDay.tryParse(entry.substring(0, at));
    if (day == null) continue;
    final name = entry.substring(at + 1);
    if (name == 'applied') {
      applied.add(day);
      continue;
    }
    final choice = _byName(ReadinessChoice.values, name);
    if (choice != null) picks[day] = choice;
  }
  return {
    for (final MapEntry(key: day, value: choice) in picks.entries)
      day: ReadinessAnswer(
        level: ReadinessLevel.lighter,
        choice: choice,
        applied: applied.contains(day),
      ),
  };
}

/// How the day answered [answer] is eased before any workout carries a
/// mark (§11.5, the plan's expected Strain, easy-only cardio): *Keep
/// weights* holds, *Go lighter* and *Make it easier* are `lighter`,
/// anything else (or no answer, or [adjusts] off) is as planned.
ReadinessEase dayEaseOf(ReadinessAnswer? answer, {required bool adjusts}) {
  if (!adjusts || answer == null) return ReadinessEase.none;
  return switch (answer.choice) {
    ReadinessChoice.hold => ReadinessEase.hold,
    ReadinessChoice.lighter => ReadinessEase.lighter,
    _ => ReadinessEase.none,
  };
}
