import '../model/workout.dart';
import '../stats/records.dart';
import '../stats/training_sets.dart';
import 'best_set.dart';

export 'best_set.dart';

/// The shapes a shared workout image comes in, in output pixels.
enum ShareFormat {
  /// 1080 × 1080, for a feed.
  square(1080, 1080, maxRows: 5),

  /// 1080 × 1920, for a story.
  story(1080, 1920, maxRows: 7);

  const ShareFormat(this.width, this.height, {required this.maxRows});

  final int width;
  final int height;

  /// The most exercise lines the card has room for, the "and more" line
  /// included.
  final int maxRows;
}

/// What the lifter chose to show.
class ShareOptions {
  const ShareOptions({
    this.format = ShareFormat.square,
    this.isDark = false,
    this.hideWeights = false,
    this.hideBodyWeight = false,
  });

  final ShareFormat format;
  final bool isDark;

  /// No kilogram or pound figure anywhere: no volume, no loads, no body
  /// weight.
  final bool hideWeights;
  final bool hideBodyWeight;

  ShareOptions copyWith({
    ShareFormat? format,
    bool? isDark,
    bool? hideWeights,
    bool? hideBodyWeight,
  }) => ShareOptions(
    format: format ?? this.format,
    isDark: isDark ?? this.isDark,
    hideWeights: hideWeights ?? this.hideWeights,
    hideBodyWeight: hideBodyWeight ?? this.hideBodyWeight,
  );
}

/// One exercise line of the card.
class ShareExerciseRow {
  const ShareExerciseRow({
    required this.exerciseId,
    required this.setCount,
    this.best,
    this.records = const {},
    this.isWarmup = false,
  });

  final String exerciseId;

  /// Work sets, warm-ups aside; warm-ups when [isWarmup].
  final int setCount;

  /// The workout had warm-ups alone: the line is about them.
  final bool isWarmup;
  final BestSet? best;

  /// The records the workout set on the exercise.
  final Set<RecordKind> records;
}

/// Everything the card shows, as values; words and units are the
/// feature's to add.
class ShareCard {
  const ShareCard({
    required this.startedAt,
    required this.rows,
    required this.format,
    this.title,
    this.duration,
    this.volumeKg,
    this.meters,
    this.bodyWeightKg,
    this.recordCount = 0,
    this.moreExercises = 0,
  });

  /// The routine or program day; `null` for a free workout without one.
  final String? title;
  final DateTime startedAt;
  final Duration? duration;

  /// `null` when hidden or when nothing was lifted.
  final double? volumeKg;

  /// The distance of the cardio done; `null` without any.
  final num? meters;

  /// The lifter's latest weigh-in; `null` without one or when hidden.
  final double? bodyWeightKg;
  final int recordCount;
  final List<ShareExerciseRow> rows;

  /// Exercises left out for room.
  final int moreExercises;
  final ShareFormat format;
}

/// The card for [workout]. [records] are the records it set by exercise,
/// [distanceIds] the exercises logged by distance, [bodyWeightKg] the
/// lifter's latest weigh-in.
ShareCard buildShareCard(
  Workout workout, {
  required ShareOptions options,
  String? title,
  Map<String, Set<RecordKind>> records = const {},
  Set<String> distanceIds = const {},
  double? bodyWeightKg,
}) {
  final worked = [
    for (final exercise in workout.exercises)
      ?_rowOf(exercise, records, distanceIds, options),
  ];
  // A workout of warm-ups alone still says what was done.
  final all = worked.isNotEmpty
      ? worked
      : [
          for (final exercise in workout.exercises)
            ?_warmupRowOf(exercise, options),
        ];
  final rows = fitRows(all, options.format.maxRows);
  final sets = [for (final e in workout.exercises) ...e.sets];
  final volume = volumeOf(sets);
  final meters = all
      .map((row) => row.best)
      .whereType<CardioBest>()
      .fold<num>(0, (sum, best) => sum + best.meters);
  return ShareCard(
    title: title,
    startedAt: workout.startedAt,
    duration: workoutDuration(workout),
    volumeKg: options.hideWeights || volume <= 0 ? null : volume,
    meters: meters > 0 ? meters : null,
    bodyWeightKg: options.hideWeights || options.hideBodyWeight
        ? null
        : bodyWeightKg,
    recordCount: all.fold(0, (count, row) => count + row.records.length),
    rows: rows,
    moreExercises: all.length - rows.length,
    format: options.format,
  );
}

ShareExerciseRow? _rowOf(
  WorkoutExercise exercise,
  Map<String, Set<RecordKind>> records,
  Set<String> distanceIds,
  ShareOptions options,
) {
  final best = bestSetOf(
    exercise,
    distanceIds: distanceIds,
    hideWeights: options.hideWeights,
  );
  final setCount = workSetCount(exercise.sets);
  if (best == null && setCount == 0) return null;
  return ShareExerciseRow(
    exerciseId: exercise.exerciseId,
    setCount: setCount,
    best: best,
    records: records[exercise.exerciseId] ?? const {},
  );
}

ShareExerciseRow? _warmupRowOf(WorkoutExercise exercise, ShareOptions options) {
  final count = exercise.sets.where(isDoneWarmup).length;
  if (count == 0) return null;
  return ShareExerciseRow(
    exerciseId: exercise.exerciseId,
    setCount: count,
    best: bestSetOf(exercise, hideWeights: options.hideWeights, warmups: true),
    isWarmup: true,
  );
}

/// At most [maxRows] lines of [rows]: all of them when they fit; otherwise
/// one line is kept for "and more", and the rest go to the exercises that
/// set records first, then to the earliest. The kept rows stay in the
/// order they were trained.
List<ShareExerciseRow> fitRows(List<ShareExerciseRow> rows, int maxRows) {
  if (rows.length <= maxRows) return rows;
  final room = maxRows - 1;
  if (room <= 0) return const [];
  final ranked = [for (var i = 0; i < rows.length; i++) i]
    ..sort((a, b) {
      final byRecord = (rows[a].records.isEmpty ? 1 : 0).compareTo(
        rows[b].records.isEmpty ? 1 : 0,
      );
      return byRecord != 0 ? byRecord : a.compareTo(b);
    });
  final kept = ranked.take(room).toList()..sort();
  return [for (final index in kept) rows[index]];
}
