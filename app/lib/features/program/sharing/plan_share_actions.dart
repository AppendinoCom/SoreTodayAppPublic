import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/plan_share_service.dart';
import '../../../data/providers.dart';
import '../../../data/routine_folder_providers.dart';
import '../../../data/routine_repository.dart';
import '../../../domain/export/plan_file.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/file_transfer.dart';
import '../../common/option_sheet.dart';
import '../../common/notice/notice.dart';

/// Shares the routines of [ids] as a plan file through the share sheet.
Future<void> shareRoutines(
  BuildContext context,
  WidgetRef ref,
  Set<String> ids,
) => _share(context, ref, (service, at) => service.routinesFile(ids, at: at));

/// Shares the stored program [programId] as a plan file.
Future<void> shareProgram(
  BuildContext context,
  WidgetRef ref,
  String programId,
) => _share(
  context,
  ref,
  (service, at) => service.programFile(programId, at: at),
);

/// Lets the lifter tick routines of [routines] and shares those.
Future<void> chooseRoutinesToShare(
  BuildContext context,
  WidgetRef ref,
  List<StoredRoutine> routines,
) async {
  final chosen = await chooseRoutines(context, ref, routines);
  if (chosen == null || chosen.isEmpty || !context.mounted) return;
  await shareRoutines(context, ref, chosen);
}

/// Lets the lifter tick routines of [routines]; `null` when they leave.
/// [forLink] names the button for a link instead of a file.
Future<Set<String>?> chooseRoutines(
  BuildContext context,
  WidgetRef ref,
  List<StoredRoutine> routines, {
  bool forLink = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final shelf = await ref.read(routineFolderRepositoryProvider).shelf();
  if (!context.mounted) return null;
  final folders = shelf.folderNames;
  return showOptionSheet<String>(
    context,
    title: l10n.shareChooseRoutines,
    multiple: true,
    selected: {for (final entry in routines) entry.routine.id},
    doneLabel: (selected) => forLink
        ? l10n.linkChooseButton(selected.length)
        : l10n.shareChooseButton(selected.length),
    groups: [
      SheetOptionGroup([
        for (final entry in routines)
          SheetOption(
            entry.routine.id,
            entry.routine.name,
            detail: folders[entry.routine.id],
          ),
      ]),
    ],
  );
}

Future<void> _share(
  BuildContext context,
  WidgetRef ref,
  Future<PlanFile> Function(PlanShareService service, DateTime at) make,
) async {
  final l10n = AppLocalizations.of(context);
  final notices = Notices.of(context);
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null || !box.hasSize
      ? null
      : box.localToGlobal(Offset.zero) & box.size;
  try {
    final service = ref.read(planShareServiceProvider);
    final plan = await make(service, ref.read(clockProvider)());
    final directory = await ref.read(shareDirectoryProvider)();
    final file = await service.writeFile(plan, directory);
    await ref.read(shareJsonFileProvider)(file, origin: origin);
  } on Exception {
    notices.error(l10n.shareFailed);
  }
}

/// Lets the lifter pick a plan file, shows what is in it and takes it in
/// when they agree.
Future<void> importPlanFile(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final notices = Notices.of(context);
  final PlanFile plan;
  try {
    final text = await ref.read(pickTextFileProvider)(TextFileKind.json);
    if (text == null) return;
    plan = decodePlanFile(text);
  } on PlanFormatException catch (error) {
    notices.error(switch (error.problem) {
      PlanProblem.notAPlan => l10n.shareNotAPlan,
      PlanProblem.isBackup => l10n.shareIsBackup,
      PlanProblem.newerVersion => l10n.shareNewer,
      PlanProblem.damaged => l10n.shareDamaged,
    });
    return;
  } on Exception {
    notices.error(l10n.shareReadFailed);
    return;
  }
  if (!context.mounted || !await _confirm(context, plan)) return;
  try {
    final result = await ref
        .read(planShareServiceProvider)
        .merge(plan, at: ref.read(clockProvider)());
    ref.read(dataEpochProvider.notifier).bump();
    notices.show(l10n.shareImported(result.added, result.updated));
  } on Exception {
    notices.error(l10n.shareReadFailed);
  }
}

Future<bool> _confirm(BuildContext context, PlanFile plan) async {
  final agreed = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (context) => _ConfirmSheet(plan: plan),
  );
  return agreed ?? false;
}

class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet({required this.plan});

  final PlanFile plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final name = plan.name;
    final counts = [
      if (plan.programs.isNotEmpty)
        l10n.shareProgramCount(plan.programs.length),
      if (plan.routines.isNotEmpty)
        l10n.shareRoutineCount(plan.routines.length),
      if (plan.exercises.isNotEmpty) l10n.exerciseCount(plan.exercises.length),
    ].join(' · ');
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          key: const ValueKey('share_confirm'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              name == null
                  ? l10n.shareImportTitlePlain
                  : l10n.shareImportTitle(name),
              style: AppText.section.copyWith(color: c.tx),
            ),
            if (counts.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(counts, style: AppText.secondary.copyWith(color: c.tx)),
            ],
            const SizedBox(height: 10),
            Text(
              l10n.shareImportBody,
              style: AppText.bodySm.copyWith(color: c.mu),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.shareImportButton),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.extErrorClose),
            ),
          ],
        ),
      ),
    );
  }
}
