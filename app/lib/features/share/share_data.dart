import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/history_providers.dart';
import '../../data/providers.dart';
import '../../domain/cardio/cardio.dart';
import '../../domain/model/workout.dart';
import '../../domain/stats/records.dart';
import '../../domain/stats/workout_names.dart';

/// What a shared image of one workout is made from.
class WorkoutShareData {
  const WorkoutShareData({
    required this.workout,
    required this.records,
    required this.distanceIds,
    required this.names,
    this.title,
  });

  final Workout workout;

  /// The routine or program day it was; `null` for an unnamed one.
  final String? title;

  /// The records the workout set, by exercise.
  final Map<String, Set<RecordKind>> records;
  final Set<String> distanceIds;

  /// Exercise names by id.
  final Map<String, String> names;
}

/// The share data of the workout [workoutId]; `null` inside when it is
/// gone.
final workoutShareDataProvider =
    Provider.family<AsyncValue<WorkoutShareData?>, String>((ref, workoutId) {
      final programs = ref.watch(programsProvider).value ?? const {};
      final catalogue = ref.watch(exerciseCatalogueProvider).value ?? const {};
      final distanceIds = distanceExerciseIds(catalogue.values);
      return ref.watch(trainingLogProvider).whenData((log) {
        final workout = log.where((w) => w.id == workoutId).firstOrNull;
        if (workout == null) return null;
        final records = recordsByWorkout(log, distanceIds: distanceIds);
        return WorkoutShareData(
          workout: workout,
          title: workoutTitle(programs, workout),
          records: records[workout.id] ?? const {},
          distanceIds: distanceIds,
          names: {
            for (final exercise in workout.exercises)
              if (catalogue[exercise.exerciseId] case final known?)
                exercise.exerciseId: known.name,
          },
        );
      });
    });
