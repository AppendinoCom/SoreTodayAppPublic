import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/cardio_progress.dart';
import '../../../domain/workout_sheet.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/segment_clocks.dart';
import '../../cardio/session_controls.dart';
import '../workout_controller.dart';
import '../workout_widgets.dart';

/// Under a structured cardio session: no rest between sets, since its
/// rests are its own phases. Until anything is run it can be skipped;
/// once it has started, *End session* stops its clock and leaves the
/// blocks not run as they are. Nothing once it is settled or the workout
/// is finished.
class CardioNextSteps extends ConsumerWidget {
  const CardioNextSteps({
    required this.workoutId,
    required this.sheet,
    required this.view,
    required this.phases,
    super.key,
  });

  final String workoutId;
  final ExerciseSheet sheet;
  final WorkoutView view;
  final List<CardioPhase> phases;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (view.isFinished || sheet.isComplete || sheet.isEndedEarly) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final controller = ref.read(workoutProvider(workoutId).notifier);
    final hasRun = phases.any((phase) => phase.logged != null);
    final key = '$workoutId/${sheet.key}';
    final isTimed = ref.watch(
      segmentClocksProvider.select((all) => all.containsKey(key)),
    );
    final action = sheet.isSkipped
        ? (l10n.actionUnskip, Icons.undo_rounded)
        : hasRun || isTimed
        ? (l10n.cardioEndSession, Icons.stop_rounded)
        : (l10n.cardioSkipSession, Icons.skip_next_rounded);
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 10, 6, 0),
      child: Align(
        alignment: Alignment.centerRight,
        child: ActionPill(
          key: const Key('cardio_session_end'),
          label: action.$1,
          icon: action.$2,
          color: c.am,
          onTap: () {
            if (sheet.isSkipped || !(hasRun || isTimed)) {
              controller.setSkipped(sheet, isSkipped: !sheet.isSkipped);
              return;
            }
            if (isTimed) {
              SessionControls(ref, key, [
                for (final phase in phases) phase.planned,
              ]).finish();
            }
            controller.completeExercise(sheet);
          },
        ),
      ),
    );
  }
}
