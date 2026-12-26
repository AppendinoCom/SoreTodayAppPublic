import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/library/exercise_translation.dart';
import '../domain/model/exercise.dart';
import 'db/app_database.dart';
import 'exercise_library_service.dart';
import 'exercise_repository.dart';
import 'exercise_translation_providers.dart';
import 'legacy_import_service.dart';
import 'plan_texts_provider.dart';
import 'program_repository.dart';
import 'settings_repository.dart';
import 'workout_repository.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.onDevice();
  ref.onDispose(database.close);
  return database;
});

final exerciseRepositoryProvider = Provider(
  (ref) => ExerciseRepository(ref.watch(databaseProvider)),
);

final programRepositoryProvider = Provider(
  (ref) => ProgramRepository(ref.watch(databaseProvider)),
);

final workoutRepositoryProvider = Provider(
  (ref) => WorkoutRepository(ref.watch(databaseProvider)),
);

final settingsRepositoryProvider = Provider(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

final exerciseLibraryServiceProvider = Provider(
  (ref) => ExerciseLibraryService(
    ref.watch(databaseProvider),
    ref.watch(exerciseRepositoryProvider),
    ref.watch(settingsRepositoryProvider),
    () => ref.read(exerciseLibraryProvider.future),
    names: () => ref.read(exerciseNameMatcherProvider.future),
  ),
);

final legacyImportServiceProvider = Provider(
  (ref) => LegacyImportService(
    ref.watch(databaseProvider),
    ref.watch(exerciseRepositoryProvider),
    ref.watch(programRepositoryProvider),
    ref.watch(workoutRepositoryProvider),
  ),
);

/// The current moment; a test puts its own clock here.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Counts wholesale changes of the stored data (an import, a reset).
/// A provider that reads the database watches it and so loads again;
/// whoever makes such a change calls `bump`.
final dataEpochProvider = NotifierProvider<DataEpoch, int>(DataEpoch.new);

class DataEpoch extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

/// Every exercise the app knows, by id.
final exerciseCatalogueProvider = FutureProvider<Map<String, Exercise>>((
  ref,
) async {
  ref.watch(dataEpochProvider);
  final exercises = ref.watch(exerciseRepositoryProvider).all();
  final names = ref.watch(exerciseNamesProvider.future);
  final plans = ref.watch(planTextsProvider.future);
  return translatedExercises(await exercises, await names, await plans);
});

/// Brings the bundled exercise library into the database now and again
/// after every wholesale change of the data: an imported program brings
/// exercises the library also has, a reset empties it, a restored backup
/// does both. The exercise list loads again when that wrote anything. Called once, at the start
/// of the app.
void keepExerciseLibraryCurrent(ProviderContainer container) {
  Future<void> sync() async {
    final changed = await container
        .read(exerciseLibraryServiceProvider)
        .syncQuietly();
    if (changed) container.invalidate(exerciseCatalogueProvider);
  }

  container.listen(dataEpochProvider, (_, _) => sync());
  sync();
}
