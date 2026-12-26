import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/generator/load_advice.dart';
import '../domain/gym/load_grid.dart';
import '../domain/profile/exercise_preference.dart';
import '../domain/profile/training_profile.dart';
import '../domain/settings/app_prefs.dart';
import 'gym_providers.dart';
import 'prefs_provider.dart';
import 'providers.dart';

/// The lifter's training profile and exercise preferences, as stored in
/// the settings (and so synced with them).
class TrainingSetup {
  const TrainingSetup({
    TrainingProfile profile = const TrainingProfile(),
    this.preferences = const ExercisePreferences(),
    this.hasProfile = false,
    this.tracksEffort = true,
  }) : ownProfile = profile;

  /// The profile as the lifter set it.
  final TrainingProfile ownProfile;

  /// Whether the lifter tracks effort at all (`AppPrefs.trackEffort`).
  final bool tracksEffort;

  /// The profile plans are made by: the lifter's, with no effort targets
  /// where effort is not tracked, whatever the profile asks for.
  TrainingProfile get profile => tracksEffort || !ownProfile.prescribeRir
      ? ownProfile
      : ownProfile.copyWith(prescribeRir: false);
  final ExercisePreferences preferences;

  /// Whether the lifter ever saved a profile; until then the defaults
  /// stand in.
  final bool hasProfile;
}

final trainingSetupProvider =
    AsyncNotifierProvider<TrainingSetupController, TrainingSetup>(
      TrainingSetupController.new,
    );

class TrainingSetupController extends AsyncNotifier<TrainingSetup> {
  @override
  Future<TrainingSetup> build() async {
    ref.watch(dataEpochProvider);
    final settings = await ref.watch(settingsRepositoryProvider).all();
    final stored = settings[TrainingProfile.settingsKey];
    final prefs = await ref.watch(prefsProvider.future);
    return TrainingSetup(
      profile: TrainingProfile.fromJson(stored),
      preferences: ExercisePreferences.fromSettings(settings),
      hasProfile: stored != null,
      tracksEffort: prefs.trackEffort,
    );
  }

  Future<void> saveProfile(TrainingProfile profile) async {
    final current = await future;
    state = AsyncData(
      TrainingSetup(
        profile: profile,
        preferences: current.preferences,
        hasProfile: true,
        tracksEffort: current.tracksEffort,
      ),
    );
    await ref
        .read(settingsRepositoryProvider)
        .put(TrainingProfile.settingsKey, profile.toJson());
  }

  /// Marks [exerciseId] with [preference]; `null` clears the mark.
  Future<void> setPreference(
    String exerciseId,
    ExercisePreference? preference,
  ) async {
    final current = await future;
    state = AsyncData(
      TrainingSetup(
        profile: current.ownProfile,
        preferences: current.preferences.withPreference(exerciseId, preference),
        hasProfile: current.hasProfile,
        tracksEffort: current.tracksEffort,
      ),
    );
    await ref
        .read(settingsRepositoryProvider)
        .put(ExercisePreferences.settingsKeyOf(exerciseId), preference?.name);
  }
}

/// The weights the lifter can load for an exercise in the active gym: what
/// the gym has for it, else their bar and plates, else steps of their unit.
final loadGridProvider = Provider<LoadGrid>((ref) {
  final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
  return loadGridFor(ref.watch(activeGymProvider), prefs);
});
