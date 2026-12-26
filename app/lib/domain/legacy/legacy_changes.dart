import '../model/slot.dart';
import '../model/slot_change.dart';
import 'legacy_catalog.dart';
import 'legacy_index.dart';
import 'legacy_sets.dart';

/// Converts the v2 `exerciseAlternatives` (swaps and custom exercises the
/// lifter applied "from this day on") into [SlotChange]s.
///
/// v2 keyed a swap by the original exercise name; here it lands on every
/// slot of the program that holds that exercise.
List<SlotChange> importLegacyChanges(
  Object? alternatives,
  LegacyIndex index,
  List<String> warnings,
) {
  final changes = <SlotChange>[];
  final entries = (alternatives as Map<String, Object?>?) ?? const {};
  for (final MapEntry(key: name, value: data) in entries.entries) {
    final slots = _slotsOf(index, name);
    if (slots.isEmpty) {
      warnings.add('Swap of "$name" skipped: the program has no such exercise');
      continue;
    }
    for (final change in _changesOf(data)) {
      final dayId = index.dayIdOf(change['appliedFromDay']);
      for (final (slot, slotDayId) in slots) {
        changes.add(
          SlotChange(
            slotId: slot.id,
            cycle: (change['appliedFromCycle'] as num?)?.toInt() ?? 1,
            weekNumber:
                LegacyIndex.weekNumberOf(change['appliedFromWeek']) ?? 1,
            dayId: dayId ?? slotDayId,
            patch: _patch(change['alternative'], index, warnings),
            changedAt: change['updatedAt'] == null
                ? null
                : DateTime.parse(change['updatedAt']! as String),
          ),
        );
      }
    }
  }
  return changes;
}

List<(Slot, String)> _slotsOf(LegacyIndex index, String exerciseName) {
  final matches = index.program.exercises.where((e) => e.name == exerciseName);
  if (matches.isEmpty) return const [];
  final exerciseId = matches.first.id;
  return [
    for (final day in index.program.days)
      for (final slot in day.slots)
        if (slot.exerciseId == exerciseId) (slot, day.id),
  ];
}

/// v2 stored one swap as a bare name or object, several as `changes`.
List<Map<String, Object?>> _changesOf(Object? data) {
  if (data is String) {
    return [
      {
        'alternative': {'name': data},
      },
    ];
  }
  if (data is! Map<String, Object?>) return const [];
  final changes = data['changes'];
  if (changes is List<Object?>) return changes.cast<Map<String, Object?>>();
  return data.containsKey('alternative') ? [data] : const [];
}

/// The slot patch of a swap; `null` for "back to the program's exercise".
Map<String, Object?>? _patch(
  Object? alternative,
  LegacyIndex index,
  List<String> warnings,
) {
  if (alternative == null) return null;
  if (alternative is String) {
    return {'exercise': index.exerciseIdOf(alternative), 'note': null};
  }
  final swap = alternative as Map<String, Object?>;
  final custom = (swap['customExercise'] ?? swap['exercise']);
  if (custom is Map<String, Object?>) {
    return _customPatch(swap, custom, index, warnings);
  }
  final id = index.exerciseIdOf(
    legacyAlternativeName(swap),
    muscleGroup: swap['muscle_group'],
    videoUrl: swap['youtube url'] ?? swap['youtube_url'],
    note: swap['notes'],
  );
  return {'exercise': id, 'note': null};
}

/// A custom exercise replaces the slot's exercise and, where it names
/// them, its sets, technique, rest note and input mode.
Map<String, Object?> _customPatch(
  Map<String, Object?> swap,
  Map<String, Object?> custom,
  LegacyIndex index,
  List<String> warnings,
) {
  final name = _firstText([swap['name'], custom['exercise name']]) ?? 'Custom';
  final exerciseId = index.exerciseIdOf(
    name,
    muscleGroup: custom['muscle_group'],
    videoUrl: custom['youtube url'],
    note: _firstText([custom['notes'], swap['notes']]),
    substitutionIds: [
      for (final substitute in legacyAlternatives(custom))
        index.exerciseIdOf(
          legacyAlternativeName(substitute),
          videoUrl: substitute['youtube url'] ?? substitute['youtube_url'],
        ),
    ],
  );
  final planned = Slot(
    id: '',
    exerciseId: exerciseId,
    sets: legacyPlannedSets(custom),
  ).toJson();
  final technique = custom['last-intensity-technique'] as String?;
  final inputMode = custom['sets_input_mode'] as String?;
  return {
    'exercise': exerciseId,
    'note': null,
    if (_namesSets(custom))
      for (final key in const ['warmups', 'sets', 'extensions'])
        key: planned[key],
    if (custom.containsKey('last-intensity-technique'))
      'technique': _techniqueId(technique, index, warnings),
    if (custom.containsKey('rest')) 'restNote': custom['rest'],
    if (custom.containsKey('sets_input_mode'))
      'input': inputMode == SetInputMode.numeric.name ? null : inputMode,
  };
}

bool _namesSets(Map<String, Object?> custom) =>
    custom.containsKey('warm-up-sets') ||
    custom.containsKey('working-sets') ||
    custom.containsKey('last-intensity-sets');

String? _techniqueId(String? name, LegacyIndex index, List<String> warnings) {
  if (name == null) return null;
  for (final technique in index.program.techniques) {
    if (technique.name == name) return technique.id;
  }
  warnings.add('Technique "$name" of a custom exercise is not in the program');
  return null;
}

String? _firstText(List<Object?> candidates) {
  for (final candidate in candidates) {
    if (candidate is String && candidate.trim().isNotEmpty) return candidate;
  }
  return null;
}
