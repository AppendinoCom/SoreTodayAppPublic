import 'package:soretoday/domain/legacy/legacy_catalog.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/slot.dart';

/// What a v2 exercise entry prescribes, in a shape that can be compared
/// with [resolvedView].
Map<String, Object?> legacyView(Map<String, Object?> entry) => {
  'name': entry['exercise name'],
  'warmups': [
    for (final set in _maps(entry['warm-up-sets']))
      [_label(set['reps']), set['intensity'], set['rest-seconds']],
  ],
  'working': [
    for (final set in _maps(entry['working-sets']))
      [_label(set['rep-range']), set['rir'], set['rest-seconds']],
  ],
  'extensions': [
    for (final set in _maps(entry['last-intensity-sets']))
      {
        'reps': _label(set['rep-range'] ?? set['reps']),
        'rir': set['rir'],
        'rest': set['rest-seconds'],
        'weightChange': set['weight-change'],
        'holdSeconds': set['hold-seconds'],
        'holdPosition': set['hold-position'],
        'rom': set['rom'],
        'tempo': set['tempo'],
        'allowExtraSets': set['allow-extra-sets'],
        'positionChange': set['position-change'],
        'technique': set['technique'],
      },
  ],
  'technique': entry['last-intensity-technique'],
  'rest': entry['rest'],
  'notes': entry['notes'] ?? '',
  'input': entry['sets_input_mode'] ?? 'numeric',
  'superset': entry['superset-group'],
  'supersetRest': entry['superset-rest-seconds'],
  'alternatives': [
    for (final alternative in legacyAlternatives(entry))
      legacyAlternativeName(alternative),
  ],
};

/// The same shape, read from a slot resolved for one week of [program].
Map<String, Object?> resolvedView(Program program, Slot slot) {
  final exercises = {for (final e in program.exercises) e.id: e};
  final techniques = {for (final t in program.techniques) t.id: t};
  final exercise = exercises[slot.exerciseId]!;
  final extensions = slot.sets.where(
    (set) => set.type != SetType.warmup && set.type != SetType.working,
  );
  return {
    'name': exercise.name,
    'warmups': [
      for (final set in slot.sets.where((s) => s.type == SetType.warmup))
        [set.reps?.label, set.intensity, set.restSeconds],
    ],
    'working': [
      for (final set in slot.sets.where((s) => s.type == SetType.working))
        [set.reps?.label, set.rir, set.restSeconds],
    ],
    'extensions': [
      for (final set in extensions)
        {
          'reps': set.reps?.label,
          'rir': set.rir,
          'rest': set.restSeconds,
          'weightChange': set.weightChange,
          'holdSeconds': set.holdSeconds,
          'holdPosition': set.holdPosition,
          'rom': set.rom,
          'tempo': set.tempo,
          'allowExtraSets': set.allowExtraSets,
          'positionChange': set.positionChange,
          'technique': set.technique,
        },
    ],
    'technique': techniques[slot.techniqueId]?.name,
    'rest': slot.restNote,
    'notes': slot.note ?? exercise.note ?? '',
    'input': slot.inputMode.name,
    'superset': slot.supersetGroup,
    'supersetRest': slot.supersetRestSeconds,
    'alternatives': [
      for (final id in slot.substitutionIds ?? exercise.substitutionIds)
        exercises[id]!.name,
    ],
  };
}

String? _label(Object? reps) => reps == null ? null : '$reps'.trim();

List<Map<String, Object?>> _maps(Object? value) => value == null
    ? const []
    : (value as List<Object?>).cast<Map<String, Object?>>();
