import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/program.dart';
import '../domain/model/workout.dart';
import 'history_repository.dart';
import 'providers.dart';

final historyRepositoryProvider = Provider(
  (ref) => HistoryRepository(ref.watch(databaseProvider)),
);

/// The whole training log, newest workout first. Stays current: it loads
/// again whenever a workout or a set changes, and after an import.
final trainingLogProvider = StreamProvider<List<Workout>>((ref) async* {
  ref.watch(dataEpochProvider);
  final repository = ref.watch(historyRepositoryProvider);
  yield await repository.workouts();
  await for (final _ in repository.changes()) {
    yield await repository.workouts();
  }
});

/// The lifter's programs by id, to name the days workouts were done on.
final programsProvider = FutureProvider<Map<String, Program>>((ref) {
  ref.watch(dataEpochProvider);
  return ref.watch(historyRepositoryProvider).programs();
});
