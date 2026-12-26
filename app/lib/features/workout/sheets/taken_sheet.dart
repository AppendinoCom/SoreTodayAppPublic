import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/gym_providers.dart';
import '../../../data/history_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/recovery_providers.dart';
import '../../../domain/gym/gym.dart';
import '../../../domain/gym/taken_equipment.dart';
import '../../../domain/model/exercise.dart';
import '../../../domain/model/workout.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/workout_sheet.dart';
import '../../../domain/workout_sheet/do_later.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/cardio_text.dart';
import '../../common/exercise_media/exercise_thumbnail.dart';
import '../../common/notice/notice.dart';
import '../../common/stats/muscle_labels.dart';
import '../workout_controller.dart';
import '../workout_widgets.dart';
import 'taken_choice.dart';
import 'taken_text.dart';

/// What to do while somebody is on the equipment of an exercise: the next
/// exercise first, or another one for the same muscle done elsewhere in
/// the gym. A tap does it, for this workout only, and can be undone.
Future<void> showTakenSheet(
  BuildContext context, {
  required String workoutId,
  required ExerciseSheet sheet,
}) => showAppSheet<void>(
  context,
  (context) => _TakenSheet(workoutId: workoutId, sheetKey: sheet.key),
);

class _TakenSheet extends ConsumerWidget {
  const _TakenSheet({required this.workoutId, required this.sheetKey});

  final String workoutId;
  final String sheetKey;

  Future<void> _swap(
    BuildContext context,
    WidgetRef ref,
    ExerciseSheet sheet,
    String exerciseId,
  ) async {
    final swapped = AppLocalizations.of(context).takenSwapped;
    final notices = Notices.of(context);
    final controller = ref.read(workoutProvider(workoutId).notifier);
    Navigator.of(context).pop();
    final before = await controller.swapTaken(sheet, exerciseId);
    notices.show(
      swapped,
      action: NoticeAction(onPressed: () => controller.undoSwap(before)),
    );
  }

  Future<void> _fromLibrary(
    BuildContext context,
    WidgetRef ref,
    ExerciseSheet sheet,
  ) async {
    final id = await context.push<String>(exercisePickerRoute);
    if (id == null || !context.mounted || id == sheet.exerciseId) return;
    await _swap(context, ref, sheet, id);
  }

  Future<void> _putOff(
    BuildContext context,
    WidgetRef ref,
    ExerciseSheet sheet,
    LaterMove move, {
    required String moved,
  }) async {
    final notices = Notices.of(context);
    final controller = ref.read(workoutProvider(workoutId).notifier);
    Navigator.of(context).pop();
    final before = await controller.putOff(sheet, move);
    notices.show(
      moved,
      action: NoticeAction(onPressed: () => controller.undoPutOff(before)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(workoutProvider(workoutId)).value;
    final sheet = view?.sheetOf(sheetKey);
    final current = view?.exercises[sheet?.exerciseId];
    final taken = current == null ? null : takenNeedOf(current);
    if (view == null || sheet == null || current == null || taken == null) {
      return const SizedBox.shrink();
    }
    final gym = ref.watch(activeGymProvider);
    final move = laterMoveOf(
      view.sheets,
      sheet.key,
      canDoNow: (other) {
        final exercise = view.exercises[other.exerciseId];
        return exercise == null || canDoWithout(exercise, taken, gym);
      },
    );
    return SheetFrame(
      title: l10n.takenTitle(equipmentLabel(l10n, shownNeed(taken, gym))),
      subtitle: l10n.takenSetsToDo(
        current.name,
        sheet.totalCount - sheet.doneCount,
      ),
      child: ListView(
        shrinkWrap: true,
        children: [
          if (move != null) ...[
            TakenHeading(l10n.takenLater),
            _later(context, ref, view, sheet, move),
            const SizedBox(height: 12),
          ],
          TakenHeading(l10n.takenInstead),
          ..._instead(context, ref, view, sheet, gymWithout(gym, taken)),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: ActionPill(
              key: const Key('taken_library'),
              label: l10n.gymChooseFromLibrary,
              icon: Icons.search_rounded,
              color: context.c.ac,
              onTap: () => _fromLibrary(context, ref, sheet),
            ),
          ),
        ],
      ),
    );
  }

  Widget _later(
    BuildContext context,
    WidgetRef ref,
    WorkoutView view,
    ExerciseSheet sheet,
    LaterMove move,
  ) {
    final l10n = AppLocalizations.of(context);
    String nameOf(ExerciseSheet sheet) =>
        view.exercises[sheet.exerciseId]?.name ?? l10n.unknownExercise;
    final first = move.first.map(nameOf).join(' + ');
    return TakenChoice(
      key: const Key('taken_later'),
      leading: const LaterTile(),
      title: l10n.takenDoFirst(first),
      subtitle: l10n.takenThenBack(nameOf(sheet)),
      onTap: () => _putOff(
        context,
        ref,
        sheet,
        move,
        moved: l10n.takenMoved(nameOf(sheet), first),
      ),
    );
  }

  /// The exercises to do instead, with what they are done on in [free],
  /// the gym without what is taken, and how they went last time.
  List<Widget> _instead(
    BuildContext context,
    WidgetRef ref,
    WorkoutView view,
    ExerciseSheet sheet,
    Gym free,
  ) {
    final l10n = AppLocalizations.of(context);
    final offered = _offeredFor(ref, view, sheet);
    if (offered.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 0, 2, 8),
          child: Text(
            l10n.gymSuggestedNone,
            style: AppText.bodySm.copyWith(color: context.c.mu),
          ),
        ),
      ];
    }
    final log = ref.watch(trainingLogProvider).value ?? const <Workout>[];
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final originalId = view.originalExerciseIdOf(sheet);
    return [
      for (final exercise in offered)
        TakenChoice(
          key: Key('taken_${exercise.id}'),
          leading: ExerciseThumbnail(
            exercise: exercise,
            width: 72,
            height: 48,
            radius: 10,
          ),
          title: exercise.name,
          subtitle: takenChoiceText(
            l10n,
            exercise,
            gym: free,
            last: lastSetOf(exercise, log, exceptWorkoutId: workoutId),
            unit: prefs.weightUnit,
            distance: ref.watch(distanceUnitProvider),
            isOriginal: exercise.id == originalId,
          ),
          onTap: () => _swap(context, ref, sheet, exercise.id),
        ),
    ];
  }

  List<Exercise> _offeredFor(
    WidgetRef ref,
    WorkoutView view,
    ExerciseSheet sheet,
  ) {
    final current = view.exercises[sheet.exerciseId]!;
    return substitutesElsewhere(
      current: current,
      like: view.exercises[view.originalExerciseIdOf(sheet)] ?? current,
      planned: view.plannedChoicesOf(sheet),
      catalogue: view.exercises.values,
      gym: ref.watch(activeGymProvider),
      trained: ref.watch(exerciseUseProvider).keys.toSet(),
      // What the workout has anyway is no way out: it would be done twice.
      except: {
        for (final other in view.sheets)
          if (other.slotId != sheet.slotId) other.exerciseId,
      },
    );
  }
}
