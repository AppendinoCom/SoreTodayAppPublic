import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../editor/new_program_sheet.dart';
import '../program_import.dart';
import '../sharing/plan_share_actions.dart';
import 'library_parts.dart';
import 'ready_made_row.dart';
import '../../coaching/coaching.dart';

/// The Workouts tab's Start from a plan: the ready-made ones, a program of
/// one's own, and bringing a plan in from a file or another app.
class PlansSection extends ConsumerWidget {
  const PlansSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    // While a coach manages the plan, the coach brings the programs and
    // routines; the lifter still switches programs and brings in history.
    final managed = watchPlanManager(ref) != null;
    return LibrarySection(
      title: l10n.wkPlansTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ManagedPlanNote(padding: EdgeInsets.only(bottom: 10)),
          LibraryList(
            children: [
              if (!managed) ...[
                const ReadyMadeRow(),
                LibraryRow(
                  key: const ValueKey('wk_new_program'),
                  icon: Icons.add_rounded,
                  color: c.acd,
                  tint: c.acl,
                  title: l10n.editNewProgram,
                  subtitle: l10n.wkNewProgramSub,
                  onTap: () => createProgram(context, ref),
                ),
              ],
              LibraryRow(
                key: const ValueKey('wk_import'),
                icon: Icons.ios_share_rounded,
                color: c.acd,
                tint: c.acl,
                title: l10n.wkImport,
                subtitle: l10n.wkImportSub,
                onTap: () =>
                    showImportSheet(context, ref, historyOnly: managed),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _ImportKind { planFile, program, history }

/// Asks what to bring in, then does it: a plan file someone shared, a
/// program file or an export of the old app, or the history of another
/// app.
///
/// With [historyOnly] (a coach manages the plan) only the history is offered.
Future<void> showImportSheet(
  BuildContext context,
  WidgetRef ref, {
  bool historyOnly = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final c = context.c;
  final kind = await showModalBottomSheet<_ImportKind>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    builder: (sheet) {
      Widget row(_ImportKind kind, IconData icon, String title, String sub) =>
          LibraryRow(
            key: ValueKey('wk_import_${kind.name}'),
            icon: icon,
            color: c.acd,
            tint: c.acl,
            title: title,
            subtitle: sub,
            onTap: () => Navigator.of(sheet).pop(kind),
          );
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l10n.wkImport,
                style: AppText.section.copyWith(color: c.tx),
              ),
            ),
            if (!historyOnly) ...[
              row(
                _ImportKind.planFile,
                Icons.description_outlined,
                l10n.wkImportPlanFile,
                l10n.wkImportPlanFileSub,
              ),
              row(
                _ImportKind.program,
                Icons.file_open_outlined,
                l10n.wkImportProgram,
                l10n.wkImportProgramSub,
              ),
            ],
            row(
              _ImportKind.history,
              Icons.move_to_inbox_rounded,
              l10n.wkImportHistory,
              l10n.wkImportHistorySub,
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
  if (kind == null || !context.mounted) return;
  switch (kind) {
    case _ImportKind.planFile:
      await importPlanFile(context, ref);
    case _ImportKind.program:
      await ref.read(importControllerProvider.notifier).importFromFile();
    case _ImportKind.history:
      await context.push(importSourcesRoute);
  }
}
