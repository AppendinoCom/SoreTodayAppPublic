import '../../model/exercise.dart';
import '../../model/program.dart';
import '../../model/slot.dart';
import '../edit/program_parts.dart';
import 'run_plan.dart';

/// An exercise of the lifter's plan the new version does not have.
class OwnExercise {
  const OwnExercise({
    required this.slotId,
    required this.name,
    required this.dayName,
    required this.weeks,
  });

  final String slotId;
  final String name;
  final String dayName;

  /// The weeks from 1 it is trained in, in order.
  final List<int> weeks;
}

/// The exercises of [plan] on the days of [latest] that it does not have
/// there, in the order of the plan. Days of the lifter's own are no part of
/// the update, nor are the [dropped] slots, which are the program's.
List<OwnExercise> exercisesNotIn(
  Program latest,
  RunPlan plan, {
  required Map<String, Exercise> known,
  required Set<String> dropped,
}) {
  final own = <String, OwnExercise>{};
  for (final day in latest.days) {
    final inNew = {for (final slot in day.slots) slot.id};
    for (var week = 1; week <= weekCountOf(plan.program); week++) {
      final routine = plan.day(week, day.id);
      for (final slot in routine?.slots ?? const <Slot>[]) {
        if (inNew.contains(slot.id) || dropped.contains(slot.id)) continue;
        own[slot.id] = OwnExercise(
          slotId: slot.id,
          name: known[slot.exerciseId]?.name.trim() ?? slot.exerciseId,
          dayName: routine!.name,
          weeks: [...?own[slot.id]?.weeks, week],
        );
      }
    }
  }
  return own.values.toList();
}

/// The slots of [plan] that [latest] takes out: those of [shipped], which
/// an earlier version had, while they train what [base], the version the
/// plan was brought in as, has in them. One with another exercise in it is
/// the lifter's.
Set<String> droppedSlots(
  Program latest,
  RunPlan plan, {
  required Program base,
  required Set<String> shipped,
}) {
  final inNew = {
    for (final day in latest.days)
      for (final slot in day.slots) slot.id,
  };
  final gone = shipped.difference(inNew);
  final old = RunPlan(base);
  final replaced = <String>{};
  for (final day in plan.program.days) {
    if (!day.slots.any((slot) => gone.contains(slot.id))) continue;
    for (var week = 1; week <= weekCountOf(plan.program); week++) {
      final before = {
        if (week <= weekCountOf(base))
          for (final slot in old.day(week, day.id)?.slots ?? const <Slot>[])
            slot.id: slot.exerciseId,
      };
      for (final slot in plan.day(week, day.id)!.slots) {
        final planned = before[slot.id];
        if (planned != null && planned != slot.exerciseId) {
          replaced.add(slot.id);
        }
      }
    }
  }
  return gone.difference(replaced);
}
