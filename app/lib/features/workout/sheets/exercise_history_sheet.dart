import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/history_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../domain/model/slot.dart';
import '../../../domain/run/week_kinds.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/stats/exercise_sessions.dart';
import '../../../domain/stats/records.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/stats/exercise_session_card.dart';
import '../../common/stats/stats_widgets.dart';
import '../workout_controller.dart';
import '../workout_widgets.dart';

/// Every earlier workout of an exercise, newest first, over the workout
/// in progress: a swipe down is back at the sets, nothing lost.
Future<void> showExerciseHistorySheet(
  BuildContext context, {
  required String workoutId,
  required String exerciseId,
}) => showAppSheet<void>(
  context,
  (context) =>
      _ExerciseHistorySheet(workoutId: workoutId, exerciseId: exerciseId),
);

class _ExerciseHistorySheet extends ConsumerWidget {
  const _ExerciseHistorySheet({
    required this.workoutId,
    required this.exerciseId,
  });

  final String workoutId;
  final String exerciseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final exercise = ref
        .watch(workoutProvider(workoutId))
        .value
        ?.exercises[exerciseId];
    final log = ref.watch(trainingLogProvider).value ?? const [];
    final programs = ref.watch(programsProvider).value ?? const {};
    final unit =
        (ref.watch(prefsProvider).value ?? const AppPrefs()).weightUnit;
    final now = ref.watch(clockProvider)();
    final sessions = pastSessionsOf(
      exerciseId,
      log,
      currentWorkoutId: workoutId,
      weekKinds: WeekKinds.of(programs.values),
    );
    final records = recordsOf(
      sessions,
      byDistance:
          exercise?.inputMode == SetInputMode.distance ||
          sessions.any((s) => s.sets.any((set) => set.meters != null)),
    );
    return SheetFrame(
      title: l10n.exHistory,
      subtitle: exercise?.name,
      child: sessions.isEmpty
          ? EmptyHint(
              icon: Icons.history_rounded,
              title: l10n.exNoHistoryTitle,
              body: l10n.exNoHistoryBody,
            )
          : ListView.builder(
              shrinkWrap: true,
              itemCount: sessions.length,
              itemBuilder: (context, index) => ExerciseSessionCard(
                session: sessions[index],
                records: records,
                programs: programs,
                unit: unit,
                now: now,
                opensWorkout: false,
              ),
            ),
    );
  }
}
