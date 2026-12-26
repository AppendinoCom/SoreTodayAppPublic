import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../data/cardio_providers.dart';
import '../../data/routine_providers.dart';
import '../../domain/cardio/after_lifting.dart';
import '../../domain/cardio/session_builder.dart';
import '../../domain/week_planner/planned_session.dart';
import '../../l10n/generated/app_localizations.dart';
import '../program/program.dart';
import 'planner_providers.dart';
import 'planner_text.dart';

/// Whether [session] can be started from the plan now: lifting or cardio
/// planned for today or a day still to come.
bool canStart(PlannedSession session, PlannedWeek week) =>
    !session.isRest && !session.day.isBefore(week.today);

/// Starts [session] as the workout it plans and opens it: the program's
/// day, the routine, a Smart workout for its focus (on the Smart workout
/// screen), or the cardio session as a workout of its own.
Future<void> startPlanned(
  BuildContext context,
  WidgetRef ref,
  PlannedSession session,
) async {
  final strength = session.strength;
  if (session.activity?.type == ActivityType.strength && strength == null) {
    return startFreeWorkout(context, ref);
  }
  if (session.kind == PlannedKind.cardio) {
    return _startCardio(context, ref, session);
  }
  if (strength == null) return;
  switch (strength.source) {
    case StrengthSource.program:
      final run = await ref.read(runStateProvider.future);
      final week = strength.weekNumber, day = strength.dayId;
      if (run == null || week == null || day == null || !context.mounted) {
        return;
      }
      return openDayWorkout(context, ref, run, week, day);
    case StrengthSource.routine:
      final routines = await ref.read(routineRepositoryProvider).all();
      final routine = routines
          .where((r) => r.routine.id == strength.routineId)
          .firstOrNull
          ?.routine;
      if (routine == null || !context.mounted) return;
      return startFreeWorkout(context, ref, routine: routine);
    case StrengthSource.smart:
      final focus = strength.focus;
      await context.push(
        focus == null ? generateRoute : '$generateRoute?focus=${focus.name}',
      );
  }
}

Future<void> _startCardio(
  BuildContext context,
  WidgetRef ref,
  PlannedSession session,
) async {
  final cardio = session.cardio;
  final start = ref.read(startCardioSessionProvider);
  if (cardio == null || start == null) return;
  final l10n = AppLocalizations.of(context);
  final minutes = session.minutes ?? _minutesOf(session.activity) ?? 30;
  // Blocks the lifter built start as they are. After lifting the lifter is
  // warm: no warm-up, straight into zone 2.
  final plan =
      cardio.built ??
      (session.isAfterLifting
          ? afterLiftingSession(cardio.modality, minutes)
          : buildSession(cardio.type, cardio.modality, minutes: minutes));
  final id = await start(plan, plannedTitle(l10n, session));
  await ref.read(plannerActionsProvider).link(session, id);
  if (context.mounted) await context.push(workoutRoute(id));
}

/// About how long an activity of its distance takes: 6 min a km running,
/// 2.5 cycling, 20 swimming, 12 hiking.
int? _minutesOf(ActivityPlan? activity) {
  final km = activity?.distanceKm;
  if (km == null) return null;
  final perKm = switch (activity!.type) {
    ActivityType.run => 6.0,
    ActivityType.ride => 2.5,
    ActivityType.swim => 20.0,
    ActivityType.hike => 12.0,
    _ => null,
  };
  return perKm == null ? null : (km * perKm).round();
}
