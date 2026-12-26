import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/routine_folder_providers.dart';
import '../../../data/routine_providers.dart';
import '../../../domain/model/routine.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../editor/editor_parts.dart';
import 'routine_actions.dart';
import 'routine_card.dart';

/// What the lifter picked to train besides their program.
class _Pick {
  const _Pick(this.routine);

  /// `null` for an empty workout.
  final Routine? routine;
}

/// Offers a workout besides the program's: one of the lifter's routines or
/// an empty one, and starts what they pick. The program stays where it is.
Future<void> startOtherWorkout(BuildContext context, WidgetRef ref) async {
  final pick = await showEditorSheet<_Pick>(
    context,
    (context) => const _OtherWorkoutSheet(),
  );
  if (pick == null || !context.mounted) return;
  await startFreeWorkout(context, ref, routine: pick.routine);
}

class _OtherWorkoutSheet extends ConsumerWidget {
  const _OtherWorkoutSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final routines = ref.watch(routinesProvider).value ?? const [];
    final folders = ref.watch(routineFolderNamesProvider);
    return SheetForm(
      title: l10n.rtOtherWorkout,
      subtitle: l10n.rtOtherWorkoutBody,
      footer: FilledButton.icon(
        onPressed: () => Navigator.of(context).pop(const _Pick(null)),
        icon: const Icon(Icons.add_rounded, size: 20),
        label: Text(l10n.rtStartEmptyWorkout),
      ),
      children: [
        for (final entry in routines)
          if (!entry.routine.isRest)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: c.inputBg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.option),
                  side: BorderSide(color: c.bd),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(_Pick(entry.routine)),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.routineName(entry.routine.name),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.cardTitleSm.copyWith(
                                  color: c.tx,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (folders[entry.routine.id] case final folder?)
                                Text(
                                  folder,
                                  style: AppText.caption.copyWith(color: c.tx),
                                ),
                              Text(
                                describeRoutine(l10n, entry.routine),
                                style: AppText.caption.copyWith(color: c.mu),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.play_arrow_rounded, size: 22, color: c.acd),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
