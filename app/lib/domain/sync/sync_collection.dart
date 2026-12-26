/// The kinds of rows a lifter's devices keep in step with the server, named
/// as the server names them (`api/src/engine/sync/collections.ts`), parents
/// before children: a batch goes up and a pull page is written in this
/// order, so a workout is there before its exercises and their sets.
enum SyncCollection {
  exercises('exercises'),
  gyms('gyms'),
  settings('settings'),
  programs('programs'),
  programRuns('program_runs', parent: programs, parentField: 'id'),
  slotChanges('slot_changes', parent: programs, parentField: 'program_id'),
  routineFolders('routine_folders'),
  routines('routines'),
  workouts('workouts'),
  workoutExercises(
    'workout_exercises',
    parent: workouts,
    parentField: 'workout_id',
  ),
  loggedSets(
    'logged_sets',
    parent: workoutExercises,
    parentField: 'workout_exercise_id',
  ),
  exerciseNotes('exercise_notes'),
  progressResets('progress_resets'),
  weekPlanDays('week_plan_days'),
  dayMoves('day_moves'),
  plannedSessions('planned_sessions'),

  /// A coach's note for a day (docs/adr/0005-coach-features.md): the coach
  /// writes it on the server, the device only marks it read.
  dayNotes('day_notes'),
  bodyWeights('body_weights'),
  bodyMeasurements('body_measurements'),

  /// One row a day, the day as its id (docs/WELLNESS.md 1.7). Health data.
  wellnessDays('wellness_days'),
  wellnessCheckIns('wellness_check_ins');

  const SyncCollection(this.wireName, {this.parent, this.parentField});

  /// The name on the wire and in the server's database.
  final String wireName;

  /// The collection this one hangs under: deleting the parent hides the
  /// row, and the row cannot be on the server without its parent.
  final SyncCollection? parent;

  /// The field of the row's data that holds the parent's id, or `id` when
  /// the row shares its parent's id.
  final String? parentField;

  static final Map<String, SyncCollection> _byWire = {
    for (final collection in values) collection.wireName: collection,
  };

  /// The collection of a wire name; `null` for one this app does not know
  /// (a newer server), whose rows are left alone.
  static SyncCollection? ofWire(String name) => _byWire[name];

  /// The id of the parent of a row of this collection with [id] and
  /// [data]; `null` for a collection without a parent.
  String? parentIdOf(String id, Map<String, Object?> data) =>
      switch (parentField) {
        null => null,
        'id' => id,
        final field => data[field] as String?,
      };
}

/// Where a row lives: its collection and its id.
typedef RowKey = ({SyncCollection collection, String id});
