import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/cardio_providers.dart';
import '../../data/recovery_providers.dart';
import '../../domain/generator/smart_readiness.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/open_workout_sheet.dart';
import '../wellness/wellness.dart' show readinessApplierProvider;
import 'generate_controller.dart';
import 'smart_actions.dart';
import 'smart_labels.dart';

/// Starts the Smart workout [state] proposes and gives back its id; `null`
/// when the lifter backed out. A free workout with sets in it is offered
/// to continue first; its id comes back when they do.
Future<String?> startSmartWorkout(
  BuildContext context,
  WidgetRef ref,
  GenerateState state,
  StartGeneratedWorkout start,
) async {
  final before = await makeWayForFreeWorkout(context, ref);
  if (!context.mounted) return null;
  switch (before) {
    case StartNothing():
      return null;
    case ResumeOpenWorkout(:final workoutId):
      return workoutId;
    case StartNewWorkout():
      break;
  }
  // The cardio block's exercise may not be in the database yet.
  if (state.workout.conditioning?.exerciseId case final cardio?) {
    await ref.read(ensureLibraryExerciseProvider)(cardio);
    if (!context.mounted) return null;
  }
  final l10n = AppLocalizations.of(context);
  final name = l10n.smartWorkoutName(sessionTitle(l10n, state.workout));
  // On a Readiness day the workout starts with its mark and its cut sets
  // taken out, so the tips, progression and *Undo* treat it as any other
  // eased workout and nothing cuts it again (READINESS_PLAN.md §11.6).
  final eased = smartStartOf(
    state.workout.planToStart(
      name,
      noteOf: (pick) => firstTimeNote(l10n, pick, state.prefs.weightUnit),
    ),
    state.workout.readiness,
  );
  final applier = ref.read(readinessApplierProvider);
  final id = await start(eased.plan, name, readiness: eased.mark);
  if (eased.mark != null) {
    await applier.startedEased(id, eased.plan, eased.removed);
  }
  return id;
}
