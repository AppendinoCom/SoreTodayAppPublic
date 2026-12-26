import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/onboarding/onboarding_flow.dart';
import '../domain/onboarding/onboarding_profile.dart';
import '../domain/profile/training_profile.dart';
import 'db/app_database.dart';
import 'providers.dart';
import 'training_profile_providers.dart';

/// The answers of the first start, loaded once and kept current as they
/// change. Read with `ref.watch(onboardingProfileProvider).value`.
final onboardingProfileProvider =
    AsyncNotifierProvider<OnboardingProfileController, OnboardingProfile>(
      OnboardingProfileController.new,
    );

class OnboardingProfileController extends AsyncNotifier<OnboardingProfile> {
  @override
  Future<OnboardingProfile> build() async {
    ref.watch(dataEpochProvider);
    return OnboardingProfile.fromMap(
      await ref.watch(settingsRepositoryProvider).all(),
    );
  }

  /// Changes answers by their storage key (`OnboardingProfile.key…`) and
  /// saves them. Enums go by their `name`. Goal, experience and days a
  /// week go into the training profile, the one place they are kept.
  Future<void> setAll(Map<String, Object?> changes) async {
    final loaded = await future;
    state = AsyncData((state.value ?? loaded).withChanges(changes));
    final repository = ref.read(settingsRepositoryProvider);
    for (final change in changes.entries) {
      if (OnboardingProfile.answerKeys.contains(change.key)) continue;
      await repository.put(change.key, change.value);
    }
    if (!changes.keys.any(OnboardingProfile.answerKeys.contains)) return;
    final stored = (await repository.all())[TrainingProfile.settingsKey];
    await repository.put(
      TrainingProfile.settingsKey,
      OnboardingProfile.withAnswers(stored, changes),
    );
    ref.invalidate(trainingSetupProvider);
  }

  /// The first start is over: it does not open again on its own.
  Future<void> complete() => setAll({
    OnboardingProfile.keyCompleted: true,
    OnboardingProfile.keyStep: null,
  });

  /// Opens the first start again from the welcome, as from Settings; the
  /// language is chosen by then and not asked again.
  Future<void> restart() => setAll({
    OnboardingProfile.keyCompleted: null,
    OnboardingProfile.keyStep: OnboardingStep.welcome.name,
  });
}

/// Whether the first start should open: only on a device with nothing
/// trained, planned or set up yet. A device that already has a workout, a
/// program or a routine counts as past it, and is marked so for good.
final onboardingNeededProvider = FutureProvider<bool>((ref) async {
  final profile = await ref.watch(onboardingProfileProvider.future);
  if (profile.isCompleted) return false;
  final hasData = await hasTrainingData(ref.read(databaseProvider));
  if (!hasData) return true;
  // A lifter who trained here before the first start existed knows the
  // app: neither the first start nor the "Get started" list is for them.
  await ref.read(onboardingProfileProvider.notifier).setAll({
    OnboardingProfile.keyCompleted: true,
    OnboardingProfile.keyChecklistDismissed: true,
  });
  return false;
});

/// Whether [db] holds a workout, a program or a routine.
Future<bool> hasTrainingData(AppDatabase db) async {
  Future<bool> any(TableInfo<Table, Object?> table) async =>
      (await (db.selectOnly(table)
                ..addColumns([const Constant(1)])
                ..limit(1))
              .get())
          .isNotEmpty;
  return await any(db.workouts) ||
      await any(db.programs) ||
      await any(db.routines);
}
