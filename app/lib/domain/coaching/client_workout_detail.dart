/// One set of a client's workout as the coach reads it.
class ClientSet {
  const ClientSet({
    required this.type,
    this.weight,
    this.weightText,
    this.reps,
    this.seconds,
    this.meters,
    this.rir,
  });

  static ClientSet fromWire(Map<String, Object?> json) => ClientSet(
    type: json['type'] as String? ?? 'working',
    weight: (json['weight'] as num?)?.toDouble(),
    weightText: json['weight_text'] as String?,
    reps: (json['reps'] as num?)?.toInt(),
    seconds: (json['seconds'] as num?)?.toInt(),
    meters: (json['meters'] as num?)?.toDouble(),
    rir: (json['rir'] as num?)?.toDouble(),
  );

  /// `working`, `warmup`, `drop`, `failure` and the like, as logged.
  final String type;
  final double? weight;
  final String? weightText;
  final int? reps;
  final int? seconds;
  final double? meters;
  final double? rir;

  bool get warmup => type == 'warmup';
}

class ClientExercise {
  const ClientExercise({
    required this.exerciseId,
    required this.sets,
    this.skipped = false,
  });

  final String exerciseId;
  final List<ClientSet> sets;
  final bool skipped;
}

/// The kinds of record an exercise can set (`GET /v1/stats/records`).
enum RecordKind {
  heaviestWeight,
  bestOneRepMax,
  mostReps,
  bestSessionVolume,
  longestSeconds,
  longestMeters,
}

/// A record the client set in this workout.
class WorkoutRecord {
  const WorkoutRecord({
    required this.exerciseId,
    required this.kind,
    required this.value,
  });

  final String exerciseId;
  final RecordKind kind;
  final double value;
}

/// A client's workout, read only: exercises in order with their sets, the
/// totals, the client's note and the records it holds.
class ClientWorkoutDetail {
  const ClientWorkoutDetail({
    required this.id,
    required this.title,
    required this.startedAt,
    required this.exercises,
    this.completedAt,
    this.note,
    this.durationSeconds,
    this.volume,
    this.workSets = 0,
    this.records = const [],
    this.names = const {},
  });

  static ClientWorkoutDetail fromWire(
    Map<String, Object?> json, {
    Map<String, Object?> records = const {},
  }) {
    final id = json['id']! as String;
    final totals = _map(json['totals']);
    final exercises = [
      for (final row in _maps(json['exercises']))
        ClientExercise(
          exerciseId: row['exercise_id']! as String,
          skipped: row['skipped'] == true,
          sets: [for (final set in _maps(row['sets'])) ClientSet.fromWire(set)],
        ),
    ];
    final (held, names) = _recordsOf(records, id);
    final note = json['note'];
    return ClientWorkoutDetail(
      id: id,
      title: json['name'] as String? ?? _map(json['plan'])['name'] as String?,
      startedAt: DateTime.parse(json['started_at']! as String),
      completedAt: json['completed_at'] is String
          ? DateTime.parse(json['completed_at']! as String)
          : null,
      note: note is String && note.trim().isNotEmpty ? note.trim() : null,
      exercises: exercises,
      durationSeconds: (totals['duration_seconds'] as num?)?.toInt(),
      volume: (totals['volume'] as num?)?.toDouble(),
      workSets: (totals['work_sets'] as num?)?.toInt() ?? 0,
      records: held,
      names: names,
    );
  }

  final String id;
  final String? title;
  final DateTime startedAt;
  final DateTime? completedAt;
  final String? note;
  final List<ClientExercise> exercises;
  final int? durationSeconds;
  final double? volume;
  final int workSets;
  final List<WorkoutRecord> records;

  /// Exercise names the server knows, for exercises of the client's own.
  final Map<String, String> names;

  List<WorkoutRecord> recordsOf(String exerciseId) => [
    for (final record in records)
      if (record.exerciseId == exerciseId) record,
  ];
}

/// The records that [workoutId] holds now, and the exercise names the
/// records summary carries.
(List<WorkoutRecord>, Map<String, String>) _recordsOf(
  Map<String, Object?> summary,
  String workoutId,
) {
  final held = <WorkoutRecord>[];
  final names = <String, String>{};
  for (final exercise in _maps(summary['exercises'])) {
    final exerciseId = exercise['exerciseId'] as String?;
    if (exerciseId == null) continue;
    if (exercise['name'] case final String name) names[exerciseId] = name;
    final records = _map(exercise['records']);
    for (final kind in RecordKind.values) {
      final record = _map(records[kind.name]);
      if (record['workoutId'] != workoutId) continue;
      final value = record['value'];
      if (value is num) {
        held.add(
          WorkoutRecord(
            exerciseId: exerciseId,
            kind: kind,
            value: value.toDouble(),
          ),
        );
      }
    }
  }
  return (held, names);
}

Iterable<Map<String, Object?>> _maps(Object? value) =>
    (value as List? ?? const []).whereType<Map<Object?, Object?>>().map(
      (item) => item.cast<String, Object?>(),
    );

Map<String, Object?> _map(Object? value) =>
    value is Map ? value.cast<String, Object?>() : const {};
