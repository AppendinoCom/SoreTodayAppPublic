import 'dart:convert';

import '../model/workout.dart';

/// What happens when the lifter leaves a workout's screen (the back arrow
/// or the back swipe).
enum LeaveAction {
  /// Nothing to decide: the workout is finished, or already gone.
  leave,

  /// The workout was only opened, nothing was done in it: it is thrown
  /// away without a question, so no workout is left running unnoticed.
  discardQuietly,

  /// Something was done: the lifter picks keep running, finish, discard
  /// or stay.
  ask,
}

/// What the lifter did in an unfinished workout beyond opening it, as far
/// as the screen knows: values typed into rows not ticked yet, and cardio
/// timers (segment clock, stopwatch, GPS) of the workout that run or ran.
class LeaveContext {
  const LeaveContext({
    this.planAtOpen,
    this.hasTypedValues = false,
    this.hasTimers = false,
  });

  /// The free workout's own plan as it was when the screen opened
  /// (`Workout.plan` encoded by [planKey]); a change to it is work done.
  final String? planAtOpen;
  final bool hasTypedValues;
  final bool hasTimers;
}

/// [plan] of a workout as a value to compare.
String? planKey(Workout workout) =>
    workout.plan == null ? null : jsonEncode(workout.plan!.toJson());

/// Whether anything was done in [workout] that leaving quietly would lose:
/// a set logged, an exercise skipped, swapped, completed early or given an
/// extra set (each leaves an exercise row), the exercises put in another
/// order, or the free workout's plan changed.
bool hasWorkInWorkout(Workout workout, {String? planAtOpen}) =>
    workout.exercises.isNotEmpty ||
    workout.exerciseOrder != null ||
    planKey(workout) != planAtOpen;

/// What leaving the screen of [workout] does; see [LeaveAction].
LeaveAction leaveActionOf(Workout? workout, LeaveContext context) {
  if (workout == null || workout.completedAt != null) return LeaveAction.leave;
  final isTouched =
      context.hasTypedValues ||
      context.hasTimers ||
      hasWorkInWorkout(workout, planAtOpen: context.planAtOpen);
  return isTouched ? LeaveAction.ask : LeaveAction.discardQuietly;
}
