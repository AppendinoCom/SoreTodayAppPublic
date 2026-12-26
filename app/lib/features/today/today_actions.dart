import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/routine_providers.dart';
import '../../domain/today/today_outlook.dart';
import '../../domain/week_planner/planned_session.dart';
import '../program/program.dart';
import '../week_planner/week_planner.dart';

/// Starts [u] as the workout it stands for: the program's day, the week
/// plan's item or the routine.
Future<void> startUpcoming(
  BuildContext context,
  WidgetRef ref,
  Upcoming u,
) async {
  final planned = u.planned;
  final position = u.position;
  if (position != null) {
    final state = await ref.read(runStateProvider.future);
    if (state == null || !context.mounted) return;
    return openDayWorkout(
      context,
      ref,
      state,
      position.weekNumber,
      position.dayId,
    );
  }
  if (planned != null) return startPlanned(context, ref, planned);
  final routineId = u.routineId;
  if (routineId == null) return;
  final routines = await ref.read(routineRepositoryProvider).all();
  final routine = routines
      .where((r) => r.routine.id == routineId)
      .firstOrNull
      ?.routine;
  if (routine == null || !context.mounted) return;
  await startFreeWorkout(context, ref, routine: routine);
}

/// The program day [u] stands for, as (week, day id): the program's own
/// day, or a lifting item of the week plan taken from the program.
({int week, String dayId})? programDayOf(Upcoming u) {
  if (u.position case final p?) return (week: p.weekNumber, dayId: p.dayId);
  final strength = u.planned?.strength;
  final week = strength?.weekNumber, day = strength?.dayId;
  if (strength?.source != StrengthSource.program || week == null) return null;
  if (day == null) return null;
  return (week: week, dayId: day);
}
