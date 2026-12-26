import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../domain/cardio/cardio_catalogue.dart';
import '../domain/cardio/cardio_entry.dart';
import '../domain/cardio/cardio_equipment.dart';
import '../domain/cardio/cardio_log.dart';
import '../domain/cardio/cardio_modality.dart';
import '../domain/cardio/cardio_plan.dart';
import '../domain/cardio/cardio_prefs.dart';
import '../domain/cardio/cardio_session.dart';
import '../domain/cardio/cardio_suggestion.dart';
import '../domain/library/muscles.dart';
import '../domain/profile/training_profile.dart';
import '../domain/week_plan/calendar_day.dart';
import '../domain/week_planner/program_proposals.dart';
import 'exercise_library_service.dart';
import 'gym_providers.dart';
import 'history_providers.dart';
import 'planned_session_providers.dart';
import 'providers.dart';
import 'recovery_providers.dart';
import 'routine_providers.dart';
import 'training_profile_providers.dart';

/// The lifter's cardio settings; the defaults until they pick any.
final cardioPrefsProvider =
    AsyncNotifierProvider<CardioPrefsController, CardioPrefs>(
      CardioPrefsController.new,
    );

class CardioPrefsController extends AsyncNotifier<CardioPrefs> {
  @override
  Future<CardioPrefs> build() async {
    ref.watch(dataEpochProvider);
    final setup = await ref.watch(trainingSetupProvider.future);
    final all = await ref.watch(settingsRepositoryProvider).all();
    return CardioPrefs.fromJson(all[cardioPrefsKey], goal: setup.profile.goal);
  }

  /// Saves [prefs]; a changed goal changes the training profile's, which
  /// the Smart workout follows too.
  Future<void> save(CardioPrefs prefs) async {
    final before = state.value;
    state = AsyncData(prefs);
    final settings = ref.read(settingsRepositoryProvider);
    await settings.put(cardioPrefsKey, prefs.toJson());
    if (before == null || before.goal == prefs.goal) return;
    final stored = (await settings.all())[TrainingProfile.settingsKey];
    await settings.put(TrainingProfile.settingsKey, {
      if (stored is Map) ...stored.cast<String, Object?>(),
      'goal': prefs.goal.name,
    });
    ref.invalidate(trainingSetupProvider);
  }
}

/// Every cardio session in the training log, oldest first.
final cardioActivitiesProvider = Provider<List<CardioActivity>>((ref) {
  final log = ref.watch(trainingLogProvider).value;
  final exercises = ref.watch(exerciseCatalogueProvider).value;
  if (log == null || exercises == null) return const [];
  return cardioActivities(log, exercises);
});

/// What the active gym allows, running and walking outside always; with
/// no gym, everything. The lifter may still start any of these by hand.
final gymCardioProvider = Provider<Set<CardioModality>>((ref) {
  final gym = ref.watch(activeGymProvider);
  return modalitiesAt(gym);
});

/// What may be suggested or planned: [gymCardioProvider] without what the
/// lifter does not do ("Activities I do").
final availableCardioProvider = Provider<Set<CardioModality>>((ref) {
  final gym = ref.watch(gymCardioProvider);
  final prefs = ref.watch(cardioPrefsProvider).value;
  return prefs == null ? gym : prefs.doneOf(gym);
});

/// The legs that carry most cardio.
const _legMuscles = [
  Muscle.quads,
  Muscle.hamstrings,
  Muscle.glutes,
  Muscle.calves,
];

/// How fresh the legs are after lifting: the least fresh leg muscle.
final legFreshnessProvider = Provider<double>((ref) {
  final recovery = ref.watch(recoveryProvider);
  return _legMuscles.map(recovery.freshnessOf).reduce(math.min);
});

/// The modality the lifter picked on the Cardio screen for today; `null`
/// lets the suggestion choose.
final cardioPickProvider = NotifierProvider<CardioPick, CardioModality?>(
  CardioPick.new,
);

class CardioPick extends Notifier<CardioModality?> {
  @override
  CardioModality? build() => null;

  void pick(CardioModality? modality) => state = modality;
}

/// Today's suggested cardio, `null` while the settings load.
final cardioSuggestionProvider = Provider<CardioSuggestion?>((ref) {
  final prefs = ref.watch(cardioPrefsProvider).value;
  if (prefs == null) return null;
  final available = ref.watch(availableCardioProvider);
  final pick = ref.watch(cardioPickProvider);
  final mayPick = ref.watch(gymCardioProvider);
  return suggestCardio(
    CardioContext(
      now: ref.watch(clockProvider)(),
      available: available,
      prefs: prefs,
      history: ref.watch(cardioActivitiesProvider),
      legFreshness: ref.watch(legFreshnessProvider),
      legsNeededSoon: _legsNeededSoon(ref),
    ),
    // Picked by hand, even what the lifter does not usually do.
    on: pick != null && mayPick.contains(pick) ? pick : null,
  );
});

/// Whether a key activity or a race on the legs is within its protected
/// 48 hours from today.
bool _legsNeededSoon(Ref ref) {
  final today = CalendarDay.of(ref.watch(clockProvider)());
  final plans = ref.watch(upcomingPlansProvider).value ?? const [];
  return plans.any(
    (p) =>
        p.importance.protects &&
        !p.isSkipped &&
        partOf(p) == ProtectedPart.legs &&
        isProtecting(p, today),
  );
}

/// Starts [session] as a workout of its own called [name] and gives back
/// the workout's id; `null` when workouts cannot be started here.
typedef StartCardioSession = Future<String> Function(
  CardioSession session,
  String name,
);

final startCardioSessionProvider = Provider<StartCardioSession?>((ref) {
  final start = ref.watch(startGeneratedWorkoutProvider);
  if (start == null) return null;
  return (session, name) async {
    final exerciseId = cardioExerciseId(session.modality);
    await _ensureExercise(ref, exerciseId);
    final plan = cardioRoutine(
      session,
      id: 'cardio-${const Uuid().v7()}',
      name: name,
      exerciseId: exerciseId,
    );
    return start(plan, name);
  };
});

/// Saves [session] as a routine of its own called [name], to start again
/// from the routines; gives back its id.
typedef SaveCardioRoutine = Future<String> Function(
  CardioSession session,
  String name,
);

final saveCardioRoutineProvider = Provider<SaveCardioRoutine>(
  (ref) => (session, name) async {
    final exerciseId = cardioExerciseId(session.modality);
    await _ensureExercise(ref, exerciseId);
    final routine = cardioRoutine(
      session,
      id: const Uuid().v7(),
      name: name,
      exerciseId: exerciseId,
    );
    await ref
        .read(routineRepositoryProvider)
        .save(routine, at: ref.read(clockProvider)());
    return routine.id;
  },
);

/// Saves [entry] as a finished workout called [name]: a session logged
/// after the fact.
typedef LogCardioEntry = Future<void> Function(CardioEntry entry, String name);

final logCardioEntryProvider = Provider<LogCardioEntry>(
  (ref) => (entry, name) async {
    final exerciseId = cardioExerciseId(entry.modality);
    await _ensureExercise(ref, exerciseId);
    final workout = cardioEntryWorkout(
      entry,
      id: const Uuid().v7(),
      name: name,
      exerciseId: exerciseId,
    );
    await ref.read(workoutRepositoryProvider).saveAll([workout]);
  },
);

/// Brings a library exercise into the database by its id when it is not
/// there yet, as a cardio block the Smart workout adds may need.
final ensureLibraryExerciseProvider = Provider<Future<void> Function(String)>(
  (ref) =>
      (exerciseId) => _ensureExercise(ref, exerciseId),
);

/// Brings the library exercise [exerciseId] into the database when the
/// library has not been brought in yet (or the lifter deleted it).
Future<void> _ensureExercise(Ref ref, String exerciseId) async {
  final exercises = ref.read(exerciseRepositoryProvider);
  if ((await exercises.all()).containsKey(exerciseId)) return;
  final library = await ref.read(exerciseLibraryProvider.future);
  final entry = library.library.entries
      .where((entry) => entry.exerciseId == exerciseId)
      .firstOrNull;
  if (entry != null) await exercises.restoreAll([entry.toExercise()]);
}
