import '../../domain/sync/sync_collection.dart';

/// How a column's value travels.
enum FieldKind {
  text,
  integer,
  real,
  flag,

  /// A moment: a date-time column here, ISO 8601 on the wire.
  instant,

  /// A text column holding JSON; on the wire the JSON value itself.
  json,
}

/// One field of a row's data and the column that holds it.
class SyncField {
  const SyncField(this.wire, this.kind, {String? column, this.sentOnly = false})
    : column = column ?? wire;

  /// The name on the wire and in the server's database.
  final String wire;
  final FieldKind kind;

  /// The column of this app's table.
  final String column;

  /// Read from [column] and sent, never written back: the day of a row
  /// whose id is the day.
  final bool sentOnly;
}

/// A table of this app that syncs as one [SyncCollection]: where its rows
/// are and how their columns map to the server's fields. Column names are
/// the server's in most places; [SyncField.column] says where not.
class SyncTableSpec {
  const SyncTableSpec(
    this.collection,
    this.table,
    this.fields, {
    this.idColumn = 'id',
    this.idIsNumber = false,
    this.derived = const {},
    this.writtenAtColumn,
  });

  final SyncCollection collection;
  final String table;
  final List<SyncField> fields;

  /// The column the row's id is in; the server's id is its text.
  final String idColumn;

  /// The id column holds a number (the weekday of the standing week).
  final bool idIsNumber;

  /// Columns of this app the server does not have, worked out from the
  /// row's data when it is written here.
  final Map<String, Object? Function(Map<String, Object?> data)> derived;

  /// The column that keeps when the row was last written, set from the
  /// row's `updated_at` when a pulled row is written here; `null` for a
  /// table without one.
  final String? writtenAtColumn;

  /// The id column as text, for comparing with a row id.
  String get idText => idIsNumber ? 'CAST($idColumn AS TEXT)' : '"$idColumn"';

  /// The column of the parent's id, `null` for a collection without one.
  String? get parentColumn => switch (collection.parentField) {
    null => null,
    'id' => idColumn,
    final field => fields.firstWhere((f) => f.wire == field).column,
  };
}

bool _isOwn(Map<String, Object?> data) => data['source'] == 'own';

const _position = [
  SyncField('program_id', FieldKind.text),
  SyncField('cycle', FieldKind.integer),
  SyncField('week_number', FieldKind.integer),
  SyncField('day_id', FieldKind.text),
];

/// Every synced table, in the order of [SyncCollection].
const syncTableSpecs = <SyncTableSpec>[
  SyncTableSpec(
    SyncCollection.exercises,
    'exercises',
    [
      SyncField('name', FieldKind.text),
      SyncField('primary_muscles', FieldKind.json),
      SyncField('secondary_muscles', FieldKind.json),
      SyncField('equipment', FieldKind.json),
      SyncField('video_url', FieldKind.text),
      SyncField('note', FieldKind.text),
      SyncField('substitution_ids', FieldKind.json),
      SyncField('input_mode', FieldKind.text),
      SyncField('source', FieldKind.text),
      SyncField('library_id', FieldKind.text),
      SyncField('instructions', FieldKind.json),
      SyncField('is_archived', FieldKind.flag),
    ],
    derived: {'is_custom': _isOwn},
  ),
  SyncTableSpec(SyncCollection.gyms, 'gyms', [
    SyncField('name', FieldKind.text),
    SyncField('equipment', FieldKind.json),
    SyncField('position', FieldKind.integer),
    SyncField('note', FieldKind.text),
    SyncField('weights', FieldKind.json),
  ]),
  SyncTableSpec(SyncCollection.settings, 'app_settings', [
    SyncField('value', FieldKind.json),
  ], idColumn: 'key'),
  SyncTableSpec(SyncCollection.programs, 'programs', [
    SyncField('name', FieldKind.text),
    SyncField('document', FieldKind.json),
    SyncField('original', FieldKind.json),
  ]),
  SyncTableSpec(SyncCollection.programRuns, 'program_runs', [
    SyncField('cycle', FieldKind.integer),
    SyncField('is_active', FieldKind.flag),
    SyncField('started_at', FieldKind.instant),
    SyncField('paused_at', FieldKind.instant),
    SyncField('next_week_number', FieldKind.integer),
    SyncField('next_day_id', FieldKind.text),
    SyncField('next_set_at', FieldKind.instant),
    SyncField('skipped_days', FieldKind.json),
  ], idColumn: 'program_id'),
  SyncTableSpec(SyncCollection.slotChanges, 'slot_changes', [
    SyncField('program_id', FieldKind.text),
    SyncField('slot_id', FieldKind.text),
    SyncField('cycle', FieldKind.integer),
    SyncField('week_number', FieldKind.integer),
    SyncField('day_id', FieldKind.text),
    SyncField('patch', FieldKind.json),
    SyncField('changed_at', FieldKind.instant),
  ]),
  SyncTableSpec(SyncCollection.routineFolders, 'routine_folders', [
    SyncField('name', FieldKind.text),
    SyncField('sort_order', FieldKind.integer),
    SyncField('created_at', FieldKind.instant),
    SyncField('edited_at', FieldKind.instant, column: 'updated_at'),
  ]),
  SyncTableSpec(SyncCollection.routines, 'routines', [
    SyncField('name', FieldKind.text),
    SyncField('document', FieldKind.json),
    SyncField('sort_order', FieldKind.integer),
    SyncField('created_at', FieldKind.instant),
    SyncField('edited_at', FieldKind.instant, column: 'updated_at'),
    SyncField('folder_id', FieldKind.text),
  ]),
  SyncTableSpec(SyncCollection.workouts, 'workouts', [
    SyncField('started_at', FieldKind.instant),
    SyncField('completed_at', FieldKind.instant),
    ..._position,
    SyncField('plan', FieldKind.json),
    SyncField('routine_id', FieldKind.text),
    SyncField('name', FieldKind.text),
    SyncField('exercise_order', FieldKind.json),
    SyncField('slot_patches', FieldKind.json),
    SyncField('imported_from', FieldKind.text),
    SyncField('readiness', FieldKind.json),
    SyncField('note', FieldKind.text),
    SyncField('paused_seconds', FieldKind.integer),
    SyncField('paused_at', FieldKind.instant),
  ]),
  SyncTableSpec(SyncCollection.workoutExercises, 'workout_exercises', [
    SyncField('workout_id', FieldKind.text),
    SyncField('position', FieldKind.integer),
    SyncField('exercise_id', FieldKind.text),
    SyncField('slot_id', FieldKind.text),
    SyncField('skipped', FieldKind.flag),
    SyncField('extra_sets', FieldKind.json),
    SyncField('removed_sets', FieldKind.json),
    SyncField('completed_at', FieldKind.instant),
  ]),
  SyncTableSpec(SyncCollection.loggedSets, 'logged_sets', [
    SyncField('workout_exercise_id', FieldKind.text),
    SyncField('type', FieldKind.text),
    SyncField('set_index', FieldKind.integer),
    SyncField('weight', FieldKind.real),
    SyncField('weight_text', FieldKind.text),
    SyncField('reps', FieldKind.integer),
    SyncField('seconds', FieldKind.integer),
    SyncField('meters', FieldKind.real),
    SyncField('rir', FieldKind.real),
    SyncField('rest_seconds_actual', FieldKind.integer),
    SyncField('logged_at', FieldKind.instant),
    SyncField('modified_at', FieldKind.instant),
    SyncField('cardio', FieldKind.json),
  ]),
  SyncTableSpec(SyncCollection.exerciseNotes, 'exercise_notes', [
    SyncField('exercise_id', FieldKind.text),
    SyncField('body', FieldKind.text),
    SyncField('created_at', FieldKind.instant),
    SyncField('edited_at', FieldKind.instant),
    ..._position,
    SyncField('sort_order', FieldKind.integer),
  ]),
  SyncTableSpec(SyncCollection.progressResets, 'progress_resets', [
    SyncField('reset_at', FieldKind.instant),
  ], idColumn: 'exercise_id'),
  SyncTableSpec(
    SyncCollection.weekPlanDays,
    'week_plan_days',
    [SyncField('routine_id', FieldKind.text)],
    idColumn: 'weekday',
    idIsNumber: true,
  ),
  SyncTableSpec(SyncCollection.dayMoves, 'day_moves', [
    SyncField('from_day', FieldKind.text),
    SyncField('to_day', FieldKind.text),
    SyncField('moved_at', FieldKind.instant),
  ]),
  SyncTableSpec(SyncCollection.plannedSessions, 'planned_sessions', [
    SyncField('day', FieldKind.text),
    SyncField('kind', FieldKind.text),
    SyncField('sort_order', FieldKind.integer),
    SyncField('document', FieldKind.json),
    SyncField('created_at', FieldKind.instant),
    SyncField('edited_at', FieldKind.instant, column: 'updated_at'),
  ]),
  SyncTableSpec(SyncCollection.dayNotes, 'day_notes', [
    SyncField('day', FieldKind.text),
    SyncField('planned_session_id', FieldKind.text),
    SyncField('body', FieldKind.text),
    SyncField('author_id', FieldKind.text),
    SyncField('author_name', FieldKind.text),
    SyncField('written_at', FieldKind.instant),
    SyncField('read_at', FieldKind.instant),
  ], writtenAtColumn: 'updated_at'),
  SyncTableSpec(SyncCollection.bodyWeights, 'body_weights', [
    SyncField('day', FieldKind.text),
    SyncField('kilograms', FieldKind.real),
  ]),
  SyncTableSpec(SyncCollection.bodyMeasurements, 'body_measurements', [
    SyncField('day', FieldKind.text),
    SyncField('kind', FieldKind.text),
    SyncField('value', FieldKind.real),
  ]),
  SyncTableSpec(SyncCollection.wellnessDays, 'wellness_days', [
    SyncField('day', FieldKind.text, column: 'id', sentOnly: true),
    SyncField('document', FieldKind.json),
  ], writtenAtColumn: 'updated_at'),
  SyncTableSpec(SyncCollection.wellnessCheckIns, 'wellness_check_ins', [
    SyncField('day', FieldKind.text, column: 'id', sentOnly: true),
    SyncField('document', FieldKind.json),
  ], writtenAtColumn: 'updated_at'),
];

/// The spec of [collection].
SyncTableSpec specOf(SyncCollection collection) =>
    syncTableSpecs[collection.index];
