import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/built_in_programs.dart';
import '../../../data/program_updates.dart';
import '../../../data/providers.dart';
import '../../../domain/builtin/built_in_program.dart';
import '../../../domain/plan/update/kept_versions.dart';
import '../../../domain/plan/update/program_update.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/notice/notice.dart';
import '../editor/editor_parts.dart';
import '../run_actions.dart';
import 'program_update_sheet.dart';

/// Shows what the newer version [entry] changes in the lifter's copy of it
/// and does what they choose: update with all or some of it, or keep the
/// copy as it is. Leaving the sheet changes nothing.
Future<void> showProgramUpdate(
  BuildContext context,
  WidgetRef ref,
  String programId,
  BuiltInProgram entry,
) async {
  final l10n = AppLocalizations.of(context);
  final latest = await ref.read(builtInProgramProvider(entry.asset).future);
  final copy = await ref.read(programRepositoryProvider).forEditing(programId);
  final update = await ref
      .read(programUpdateServiceProvider)
      .plan(programId, latest);
  if (copy == null || update == null || !context.mounted) return;
  final name = l10n.plan(copy.program.name);
  final answer = await showEditorSheet<ProgramUpdateAnswer>(
    context,
    (context) => ProgramUpdateSheet(copy: copy.program, update: update),
  );
  if (answer == null || !context.mounted) return;
  if (answer.choice == ProgramUpdateChoice.keep) {
    await _keep(ref, programId, entry.version!);
    return;
  }
  final losesEdits = update.kind == ProgramUpdateKind.losesEdits;
  if (losesEdits &&
      !await confirmAction(
        context,
        title: l10n.puReplaceTitle,
        body: l10n.puReplaceBody(name),
        confirmLabel: l10n.puReplace,
        isDestructive: true,
      )) {
    return;
  }
  final isUpdated = await ref
      .read(programUpdateServiceProvider)
      .apply(
        programId,
        latest,
        agreed: update.kind,
        selection: answer.selection,
      );
  // The plan changed for every screen that shows it.
  ref.read(dataEpochProvider.notifier).bump();
  if (!context.mounted) return;
  showEditorMessage(
    context,
    isUpdated
        ? l10n.puUpdated(l10n.plan(update.program.name))
        : l10n.puNotUpdated,
    kind: isUpdated ? NoticeKind.success : NoticeKind.info,
  );
}

Future<void> _keep(WidgetRef ref, String programId, String version) async {
  final kept = await ref.read(keptVersionsProvider.future);
  await ref
      .read(settingsRepositoryProvider)
      .put(KeptVersions.settingKey, kept.keeping(programId, version).toJson());
  ref.invalidate(keptVersionsProvider);
}
