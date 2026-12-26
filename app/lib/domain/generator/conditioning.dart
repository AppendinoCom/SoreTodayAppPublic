import '../gym/gym.dart';
import 'workout_focus.dart';
import '../model/slot.dart';
import '../profile/training_profile.dart';
import '../recovery/recovery.dart';

/// What a conditioning planner is asked: who trains, where, and how much
/// of the session the lifting leaves.
class ConditioningRequest {
  const ConditioningRequest({
    required this.profile,
    required this.sessionMinutes,
    this.gym,
    this.recovery,
    this.choice = CardioBlockChoice.auto,
    this.focus,
    this.easyMaxMinutes,
  });

  final TrainingProfile profile;

  /// The whole session the lifter has, lifting included.
  final int sessionMinutes;
  final Gym? gym;
  final RecoveryState? recovery;

  /// What the lifter asked for; [CardioBlockChoice.auto] leaves it to the
  /// planner.
  final CardioBlockChoice choice;

  /// What the lifting trains, when known: a leg day keeps cardio easy
  /// and short.
  final WorkoutFocus? focus;

  /// A lighter day for Readiness (READINESS_PLAN.md §11.6): a block after
  /// the lifting is easy zone 2 of at most this many minutes; a warm-up
  /// stays as it is. `null` on an ordinary day.
  final int? easyMaxMinutes;

  /// This request with [easyMaxMinutes].
  ConditioningRequest easyAtMost(int minutes) => ConditioningRequest(
    profile: profile,
    sessionMinutes: sessionMinutes,
    gym: gym,
    recovery: recovery,
    choice: choice,
    focus: focus,
    easyMaxMinutes: minutes,
  );
}

/// Where a cardio block goes in the session and what it is.
enum CardioBlockPlacement {
  /// A few easy minutes before the lifting.
  warmUp,

  /// A short hard (or, on tired legs, easy) block after the lifting.
  finisher,

  /// A longer easy zone 2 block after the lifting.
  zone2,
}

/// What the lifter wants as cardio in a Smart workout.
enum CardioBlockChoice {
  auto,
  warmUp,
  finisher,
  zone2,
  none;

  /// The placement asked for; `null` for [auto] and [none].
  CardioBlockPlacement? get placement => switch (this) {
    warmUp => CardioBlockPlacement.warmUp,
    finisher => CardioBlockPlacement.finisher,
    zone2 => CardioBlockPlacement.zone2,
    auto || none => null,
  };
}

/// A block of cardio or conditioning after the lifting.
class ConditioningBlock {
  const ConditioningBlock({
    required this.minutes,
    this.exerciseId,
    this.slot,
    this.placement = CardioBlockPlacement.finisher,
  });

  final int minutes;

  /// Before or after the lifting, and what kind of block.
  final CardioBlockPlacement placement;

  /// The exercise to do, when the planner chose one; without one the
  /// block is a time to fill as the lifter likes.
  final String? exerciseId;

  /// The block as a slot of the workout (its sets the planner's segments),
  /// added after the lifting when the workout starts; `null` leaves it a
  /// time to fill.
  final Slot? slot;

  int get seconds => minutes * 60;
}

/// Decides whether a smart workout ends with conditioning and how long.
/// The smart workout keeps the time free before it picks the lifts.
///
/// This is the seam for the cardio suggestion engine: it implements this
/// interface and is handed to the smart workout instead of
/// [DefaultConditioning].
abstract interface class ConditioningPlanner {
  ConditioningBlock? plan(ConditioningRequest request);
}

/// The plain default: a short block for fat loss and for general fitness
/// when the session is long enough, nothing for the other goals.
class DefaultConditioning implements ConditioningPlanner {
  const DefaultConditioning();

  @override
  ConditioningBlock? plan(ConditioningRequest request) {
    if (request.choice == CardioBlockChoice.none) return null;
    final minutes = request.sessionMinutes;
    final block = switch (request.profile.goal) {
      TrainingGoal.loseFat when minutes >= 30 => ConditioningBlock(
        minutes: minutes >= 60 ? 15 : 10,
      ),
      TrainingGoal.generalFitness when minutes >= 45 => const ConditioningBlock(
        minutes: 10,
      ),
      _ => null,
    };
    final cap = request.easyMaxMinutes;
    if (block == null || cap == null) return block;
    return ConditioningBlock(
      minutes: block.minutes < cap ? block.minutes : cap,
      placement: CardioBlockPlacement.zone2,
    );
  }
}

/// No conditioning ever.
class NoConditioning implements ConditioningPlanner {
  const NoConditioning();

  @override
  ConditioningBlock? plan(ConditioningRequest request) => null;
}
