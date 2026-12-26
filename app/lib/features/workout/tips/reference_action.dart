import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../data/tips_providers.dart';
import '../../../domain/model/slot.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/workout_sheet.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../workout_controller.dart';
import '../workout_widgets.dart';
import 'tip_providers.dart';

/// Resets where the progress of an exercise counts from, and takes that
/// back.
final progressReferenceProvider = Provider(ProgressReference.new);

class ProgressReference {
  ProgressReference(this._ref);

  final Ref _ref;

  /// What the reference of an exercise was before it was reset here, so
  /// that taking the reset back restores exactly that. Kept while the app
  /// runs; without it, taking back removes the reset altogether.
  final _before = <String, DateTime?>{};

  /// Makes the training of [workoutId] the new reference of [exerciseId].
  Future<void> use(String workoutId, String exerciseId) async {
    final references = _ref.read(progressReferenceRepositoryProvider);
    _before[exerciseId] = await references.of(exerciseId);
    await references.put(exerciseId, _ref.read(clockProvider)());
    _ref.invalidate(workoutTipHistoryProvider(workoutId));
  }

  /// Takes back what [use] did.
  Future<void> undo(String workoutId, String exerciseId) async {
    await _ref
        .read(progressReferenceRepositoryProvider)
        .put(exerciseId, _before.remove(exerciseId));
    _ref.invalidate(workoutTipHistoryProvider(workoutId));
  }
}

/// "Use as new reference", under the sets of an exercise that is done:
/// from this training on, the tips forget what was lifted before. Once
/// used in this workout it turns into its own undo.
///
/// Only where it means something: a planned exercise logged by weight,
/// with the tips switched on.
class ReferenceAction extends ConsumerWidget {
  const ReferenceAction({
    required this.workoutId,
    required this.sheet,
    super.key,
  });

  final String workoutId;
  final ExerciseSheet sheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final view = ref.watch(workoutProvider(workoutId)).value;
    final history = ref.watch(workoutTipHistoryProvider(workoutId)).value;
    final applies =
        prefs.showProgressTips &&
        sheet.isComplete &&
        sheet.slot != null &&
        sheet.inputMode == SetInputMode.numeric;
    if (!applies || view == null || history == null) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final exerciseId = sheet.exerciseId;
    final resetAt = history.resets[exerciseId];
    final isSetHere =
        resetAt != null && !resetAt.isBefore(view.workout.startedAt);
    final reference = ref.read(progressReferenceProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 14, 6, 0),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: isSetHere
            ? ActionPill(
                label: l10n.tipReferenceUndo,
                icon: Icons.flag_rounded,
                color: c.ac,
                onTap: () => reference.undo(workoutId, exerciseId),
              )
            : ActionPill(
                label: l10n.tipReferenceUse,
                icon: Icons.flag_outlined,
                onTap: () async {
                  final confirmed = await confirmAction(
                    context,
                    title: l10n.tipReferenceTitle,
                    body: l10n.tipReferenceBody(
                      view.exercises[exerciseId]?.name ?? l10n.unknownExercise,
                    ),
                    confirmLabel: l10n.tipReferenceConfirm,
                    cancelLabel: l10n.sheetCancel,
                  );
                  if (confirmed) await reference.use(workoutId, exerciseId);
                },
              ),
      ),
    );
  }
}
