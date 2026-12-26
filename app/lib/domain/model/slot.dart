import 'package:collection/collection.dart';

import '../progression/progression_rule.dart';
import 'choice_scale.dart';
import 'planned_set.dart';

export 'choice_scale.dart';

/// How the lifter records a set of this slot.
enum SetInputMode {
  /// Weight and repetitions.
  numeric,

  /// Free text instead of a weight, e.g. the colour of a band.
  text,

  /// Duration instead of repetitions.
  time,

  /// Duration and distance, for cardio and conditioning: a run, a row, a
  /// ride. The time goes in `seconds`, the distance in `meters`; pace and
  /// speed are worked out from the two, never stored.
  distance,

  /// One value picked from the slot's own ordered list ([Slot.choices])
  /// instead of a weight, e.g. a band colour; reps stay numbers. The value
  /// is logged as its label, like [text], so a set reads the same anywhere
  /// the list is not known.
  choice;

  /// A mode this version does not know reads as [text]: whatever it logs
  /// instead of a weight is still shown as words.
  static SetInputMode fromJson(String? name) => name == null
      ? SetInputMode.numeric
      : SetInputMode.values.asNameMap()[name] ?? SetInputMode.text;

  /// The load of a set is words (typed or picked), not a number.
  bool get isLoadText => this == text || this == choice;
}

/// One exercise position of a routine, with its planned sets.
///
/// The [id] is stable for the life of the routine: logged sets, notes and
/// per-week changes all refer to it, so a slot can be moved, re-planned or
/// swapped to another exercise without losing its history.
class Slot {
  const Slot({
    required this.id,
    required this.exerciseId,
    this.sets = const [],
    this.techniqueId,
    this.note,
    this.restNote,
    this.inputMode = SetInputMode.numeric,
    this.supersetGroup,
    this.supersetRestSeconds,
    this.substitutionIds,
    this.onlyWeeks,
    this.progression,
    this.choices,
    this.percentOf,
  });

  factory Slot.fromJson(Map<String, Object?> json) => Slot(
    id: json['id']! as String,
    exerciseId: json['exercise']! as String,
    sets: [
      ..._decodeSets(json['warmups'], SetType.warmup),
      ..._decodeSets(json['sets']),
      ..._decodeSets(json['extensions']),
    ],
    techniqueId: json['technique'] as String?,
    note: json['note'] as String?,
    restNote: json['restNote'] as String?,
    inputMode: SetInputMode.fromJson(json['input'] as String?),
    supersetGroup: json['superset'] as String?,
    supersetRestSeconds: json['supersetRest'] as int?,
    substitutionIds: (json['subs'] as List<Object?>?)?.cast<String>(),
    onlyWeeks: (json['weeks'] as List<Object?>?)?.cast<int>(),
    progression: ProgressionRule.fromJson(json['progression']),
    choices: json['choices'] == null
        ? null
        : ChoiceScale.fromJson(json['choices']! as Map<String, Object?>),
    percentOf: json['percentOf'] as String?,
  );

  final String id;
  final String exerciseId;
  final List<PlannedSet> sets;

  /// Named technique of the set extensions, for the info sheet.
  final String? techniqueId;

  /// Overrides the exercise's default note when set.
  final String? note;

  /// Rest guidance as the plan words it, e.g. `2-3 min`.
  final String? restNote;
  final SetInputMode inputMode;

  /// Slots of a routine sharing a group are done back to back.
  final String? supersetGroup;

  /// Rest after this slot inside its superset.
  final int? supersetRestSeconds;

  /// Overrides the exercise's default substitutions when set.
  final List<String>? substitutionIds;

  /// Program weeks (1-based) this slot exists in; `null` means every week.
  final List<int>? onlyWeeks;

  /// This exercise's own progression rule; `null` follows the routine's.
  final ProgressionRule? progression;

  /// The values a set's load is picked from, in [SetInputMode.choice]. It
  /// belongs to this slot alone: it is copied in from a saved list, so a
  /// change here changes no other plan. Kept when the mode changes, so
  /// switching back finds the list again.
  final ChoiceScale? choices;

  /// The exercise whose one-rep max the [PlannedSet.percent] of the sets
  /// counts from, e.g. the squat for a pause squat; `null` is the slot's
  /// own exercise.
  final String? percentOf;

  /// The exercise the percentages count from.
  String get maxExerciseId => percentOf ?? exerciseId;

  /// Whether any set is planned as a percentage. Only a weight can be one.
  bool get usesPercent =>
      inputMode == SetInputMode.numeric &&
      sets.any((set) => set.percent != null);

  /// The list to pick from when the slot is logged by choice.
  ChoiceScale get choiceScale => inputMode == SetInputMode.choice
      ? choices ?? const ChoiceScale()
      : const ChoiceScale();

  bool isInWeek(int weekNumber) => onlyWeeks?.contains(weekNumber) ?? true;

  Map<String, Object?> toJson() => {
    'id': id,
    'exercise': exerciseId,
    ..._encodeSetGroups(sets),
    'technique': ?techniqueId,
    'note': ?note,
    'restNote': ?restNote,
    if (inputMode != SetInputMode.numeric) 'input': inputMode.name,
    'superset': ?supersetGroup,
    'supersetRest': ?supersetRestSeconds,
    'subs': ?substitutionIds,
    'weeks': ?onlyWeeks,
    'progression': ?progression?.jsonName,
    'choices': ?choices?.toJson(),
    'percentOf': ?percentOf,
  };
}

const _deepEquality = DeepCollectionEquality();

/// Sets are written in three lists, so a week can change the working sets
/// without repeating the warm-ups: `warmups`, `sets` (working sets) and
/// `extensions` (drop sets, partials, holds...). A plan that mixes the kinds
/// in another order is written whole into `sets`, each with its type.
Map<String, Object?> _encodeSetGroups(List<PlannedSet> sets) {
  final firstWorking = sets.indexWhere((s) => s.type != SetType.warmup);
  final warmupCount = firstWorking < 0 ? sets.length : firstWorking;
  final firstExtension = sets.indexWhere(
    (s) => s.type != SetType.working,
    warmupCount,
  );
  final workingEnd = firstExtension < 0 ? sets.length : firstExtension;
  final extensions = sets.sublist(workingEnd);
  final isGrouped = extensions.every(
    (s) => s.type != SetType.warmup && s.type != SetType.working,
  );
  if (!isGrouped) return {'sets': _encodeSets(sets)};
  final warmups = [
    for (final json in _encodeSets(sets.sublist(0, warmupCount)))
      json..remove('type'),
  ];
  return {
    if (warmups.isNotEmpty) 'warmups': warmups,
    if (workingEnd > warmupCount)
      'sets': _encodeSets(sets.sublist(warmupCount, workingEnd)),
    if (extensions.isNotEmpty) 'extensions': _encodeSets(extensions),
  };
}

/// Runs of identical sets are written once with a repeat count `x`.
List<Map<String, Object?>> _encodeSets(List<PlannedSet> sets) {
  final encoded = <Map<String, Object?>>[];
  var run = 0;
  for (final set in sets) {
    final json = set.toJson();
    if (run > 0 && _deepEquality.equals(encoded.last, json)) {
      run++;
      continue;
    }
    if (run > 1) encoded.last = {'x': run, ...encoded.last};
    encoded.add(json);
    run = 1;
  }
  if (run > 1) encoded.last = {'x': run, ...encoded.last};
  return encoded;
}

List<PlannedSet> _decodeSets(Object? value, [SetType? type]) {
  if (value == null) return const [];
  final sets = <PlannedSet>[];
  for (final entry in (value as List<Object?>).cast<Map<String, Object?>>()) {
    final repeat = entry['x'] as int? ?? 1;
    final set = PlannedSet.fromJson({...entry, 'type': ?type?.name});
    for (var i = 0; i < repeat; i++) {
      sets.add(set);
    }
  }
  return sets;
}
