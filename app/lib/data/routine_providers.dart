import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../domain/model/workout.dart';
import 'providers.dart';
import 'routine_repository.dart';
import 'workout_repository.dart';

final routineRepositoryProvider = Provider(
  (ref) => RoutineRepository(ref.watch(databaseProvider)),
);

/// The lifter's routines in their order. Stays current: it loads again
/// whenever a routine changes or a workout is started from one.
final routinesProvider = StreamProvider<List<StoredRoutine>>((ref) async* {
  ref.watch(dataEpochProvider);
  final repository = ref.watch(routineRepositoryProvider);
  yield await repository.all();
  await for (final _ in repository.changes()) {
    yield await repository.all();
  }
});

/// How long a free workout left unfinished still counts as the one in
/// progress. An older one is found in the history.
const openWorkoutWindow = Duration(hours: 24);

/// The free workout in progress, if there is one: the last one started
/// within [openWorkoutWindow] and not finished.
final openFreeWorkoutProvider = StreamProvider<Workout?>((ref) async* {
  ref.watch(dataEpochProvider);
  final repository = ref.watch(workoutRepositoryProvider);
  // Read once: a stream left over from an earlier build may still load
  // after this provider rebuilt, when its ref can no longer be used.
  final clock = ref.read(clockProvider);
  Future<Workout?> load() => _openFreeWorkout(repository, clock);
  yield await load();
  await for (final _ in repository.changes()) {
    yield await load();
  }
});

Future<Workout?> _openFreeWorkout(
  WorkoutRepository repository,
  DateTime Function() clock,
) => repository.openFreeWorkout(since: clock().subtract(openWorkoutWindow));

/// Reads a provider once, as `ref.read` and `ProviderContainer.read` do.
typedef ProviderReader = T Function<T>(ProviderListenable<T> provider);

/// The free workout in progress, read once from the database. A one-time
/// look never awaits [openFreeWorkoutProvider]'s future: when no visible
/// screen watches it, a sync that renews the data rebuilds it while paused
/// and that future never completes ("Do again" then did nothing).
Future<Workout?> readOpenFreeWorkout(ProviderReader read) =>
    _openFreeWorkout(read(workoutRepositoryProvider), read(clockProvider));
