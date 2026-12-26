import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/auto_backup/auto_backup_controller.dart';
import '../../data/providers.dart';
import '../../data/routine_providers.dart';
import '../../domain/model/workout.dart';
import '../../l10n/generated/app_localizations.dart';

/// What to do before a new workout outside the program starts, with the
/// free workout that may still be in progress taken care of.
sealed class BeforeFreeStart {
  const BeforeFreeStart();
}

/// Nothing is in the way (any more): start the new workout.
final class StartNewWorkout extends BeforeFreeStart {
  const StartNewWorkout();
}

/// The lifter would rather go on with the workout in progress.
final class ResumeOpenWorkout extends BeforeFreeStart {
  const ResumeOpenWorkout(this.workoutId);

  final String workoutId;
}

/// The lifter left the question: start nothing.
final class StartNothing extends BeforeFreeStart {
  const StartNothing();
}

/// Makes way for a new free workout, so that one in progress is not left
/// behind unnoticed: one with nothing logged gives way, one with sets is
/// offered to continue, or to finish so that the new one can start.
Future<BeforeFreeStart> makeWayForFreeWorkout(
  BuildContext context,
  WidgetRef ref,
) async {
  final open = await readOpenFreeWorkout(ref.read);
  if (open == null || !context.mounted) {
    return open == null ? const StartNewWorkout() : const StartNothing();
  }
  final workouts = ref.read(workoutRepositoryProvider);
  if (open.exercises.every((exercise) => exercise.sets.isEmpty)) {
    await workouts.delete(open.id);
    return const StartNewWorkout();
  }
  final choice = await _askAboutOpen(context, open);
  switch (choice) {
    case null:
      return const StartNothing();
    case _OpenChoice.resume:
      return ResumeOpenWorkout(open.id);
    case _OpenChoice.startNew:
      await workouts.setCompleted(open.id, ref.read(clockProvider)());
      ref.read(autoBackupProvider.notifier).request();
      return const StartNewWorkout();
  }
}

enum _OpenChoice { resume, startNew }

Future<_OpenChoice?> _askAboutOpen(BuildContext context, Workout open) =>
    showModalBottomSheet<_OpenChoice>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      builder: (context) => _OpenWorkoutSheet(open: open),
    );

/// "A workout is in progress": continue it, or finish it and start new.
class _OpenWorkoutSheet extends StatelessWidget {
  const _OpenWorkoutSheet({required this.open});

  final Workout open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final name = open.name?.trim() ?? '';
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Column(
          key: const Key('open_workout_sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.rtOpenWorkoutTitle,
              style: AppText.detailTitle.copyWith(color: c.tx, fontSize: 22),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.rtOpenWorkoutBody(name.isEmpty ? l10n.rtFreeWorkout : name),
              style: AppText.bodySm.copyWith(color: c.mu),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_OpenChoice.resume),
              child: Text(l10n.rtContinueWorkout),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(_OpenChoice.startNew),
              child: Text(l10n.rtFinishAndStartNew),
            ),
          ],
        ),
      ),
    );
  }
}
