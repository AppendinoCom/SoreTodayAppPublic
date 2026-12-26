import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/recovery_providers.dart';
import '../../data/training_profile_providers.dart';
import '../../data/workout_providers.dart';
import '../../data/workout_starter.dart';
import '../../domain/generator/adapted_day.dart';
import '../../domain/gym/gym.dart';
import '../../domain/model/routine.dart';
import '../../domain/model/workout.dart';
import '../../domain/profile/exercise_preference.dart';
import '../program/program.dart';

/// Today's program day made fit for the gym the lifter is in: offered on
/// the Smart workout screen when the gym cannot do all of the day, or the
/// program is paused.
class AdaptedDayOffer {
  const AdaptedDayOffer({
    required this.state,
    required this.position,
    required this.day,
    required this.isPaused,
  });

  final RunState state;
  final ProgramPosition position;
  final AdaptedDay day;

  /// A paused program's day is trained as a workout of its own, so the
  /// program stays where it was.
  final bool isPaused;

  String get programName => state.run.program.name;
  String get dayName => day.routine.name;
}

/// The offer for [gym]; `null` without a program, a day up next, or a
/// reason to adapt it.
final adaptedDayOfferProvider = FutureProvider.autoDispose
    .family<AdaptedDayOffer?, Gym?>((ref, gym) async {
      final state = await ref.watch(runStateProvider.future);
      final position = state?.progress.next;
      if (state == null || position == null) return null;
      final plan = state.progress.plan(position.weekNumber, position.dayId);
      if (plan.slots.isEmpty) return null;
      final setup = await ref.watch(trainingSetupProvider.future);
      final day = gym == null
          ? AdaptedDay(routine: plan, swaps: const [])
          : adaptDayToGym(
              plan,
              state.exercises,
              gym,
              trained: ref.watch(exerciseUseProvider).keys.toSet(),
              excluded: setup.preferences.marked(ExercisePreference.never),
            );
      final isPaused = state.run.isPaused;
      if (!isPaused && day.made.isEmpty) return null;
      return AdaptedDayOffer(
        state: state,
        position: position,
        day: day,
        isPaused: isPaused,
      );
    });

/// Starts the adapted day and gives back the workout's id.
///
/// A running program's day is opened as that day of the program, with
/// the swaps made in it, so the program moves on as usual. A paused
/// program's day is a free workout with the adapted plan as its own.
Future<String> startAdaptedDay(Ref ref, AdaptedDayOffer offer) async {
  if (offer.isPaused) {
    final plan = offer.day.routine;
    return ref
        .read(workoutStarterProvider)
        .start(
          plan: Routine(id: plan.id, name: offer.dayName, slots: plan.slots),
          name: offer.dayName,
        );
  }
  final workoutId = await ref
      .read(runControllerProvider)
      .openWorkout(
        offer.state,
        offer.position.weekNumber,
        offer.position.dayId,
      );
  final sessions = ref.read(workoutSessionRepositoryProvider);
  for (final swap in offer.day.made) {
    await sessions.setSlotExercise(
      workoutId,
      slotId: swap.slotId,
      exerciseId: swap.replacement!.id,
      isPlanned: false,
    );
  }
  return workoutId;
}

/// The way the screen starts an adapted day; replaced in tests.
final startAdaptedDayProvider =
    Provider<Future<String> Function(AdaptedDayOffer offer)>(
      (ref) =>
          (offer) => startAdaptedDay(ref, offer),
    );
