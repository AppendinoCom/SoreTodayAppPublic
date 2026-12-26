import '../model/planned_set.dart';
import '../model/rep_target.dart';

/// The planned sets of a SoreToday v2 exercise entry: warm-ups, working
/// sets, then the last-set intensity sets as set extensions.
///
/// In v2 an intensity set's `rest-seconds` is the rest *before* it; the
/// number is kept as is.
List<PlannedSet> legacyPlannedSets(Map<String, Object?> exercise) => [
  for (final set in _maps(exercise['warm-up-sets']))
    PlannedSet(
      type: SetType.warmup,
      reps: _reps(set['reps']),
      intensity: set['intensity'] as String?,
      restSeconds: _int(set['rest-seconds']),
    ),
  for (final set in _maps(exercise['working-sets']))
    PlannedSet(
      reps: _reps(set['rep-range']),
      rir: set['rir'] as num?,
      restSeconds: _int(set['rest-seconds']),
    ),
  for (final set in _maps(exercise['last-intensity-sets'])) _extension(set),
];

PlannedSet _extension(Map<String, Object?> set) => PlannedSet(
  type: _extensionType(set),
  reps: _reps(set['rep-range'] ?? set['reps']),
  rir: set['rir'] as num?,
  restSeconds: _int(set['rest-seconds']),
  weightChange: set['weight-change'] as String?,
  holdSeconds: _int(set['hold-seconds']),
  holdPosition: set['hold-position'] as String?,
  rom: set['rom'] as String?,
  tempo: set['tempo'] as String?,
  allowExtraSets: set['allow-extra-sets'] as bool?,
  positionChange: set['position-change'] as String?,
  technique: set['technique'] as String?,
);

SetType _extensionType(Map<String, Object?> set) {
  if (set['weight-change'] != null) return SetType.drop;
  if (set['hold-seconds'] != null) return SetType.hold;
  if ((set['rom'] as String?)?.startsWith('partial') ?? false) {
    return SetType.partial;
  }
  if (set['allow-extra-sets'] == true) return SetType.myoRep;
  return SetType.extension;
}

RepTarget? _reps(Object? value) =>
    value == null ? null : RepTarget.parse('$value');

int? _int(Object? value) => (value as num?)?.toInt();

List<Map<String, Object?>> _maps(Object? value) => value == null
    ? const []
    : (value as List<Object?>).cast<Map<String, Object?>>();
