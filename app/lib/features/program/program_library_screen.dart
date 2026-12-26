import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/program_repository.dart';
import '../../domain/plan/day_range.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../coaching/coaching.dart';
import '../common/choices/action_sheet.dart';
import 'editor/new_program_sheet.dart';
import 'plan_text.dart';
import 'program_import.dart';
import 'program_library_state.dart';
import 'run_actions.dart';
import 'run_state.dart';
import 'run_text.dart';
import 'run_widgets.dart';
import 'sharing/link_actions.dart';
import 'sharing/plan_share_actions.dart';
import 'sharing/plans_menu.dart';
import 'library/library_parts.dart';
import 'library/ready_made_row.dart';
import 'updates/program_update_line.dart';
import '../common/glass/glass.dart';

/// The programs on the device: switch to another one, make a new one or a
/// copy, edit one, bring one in from a file, delete one that is not in use.
class ProgramLibraryScreen extends ConsumerWidget {
  const ProgramLibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final import = ref.watch(importControllerProvider).phase;
    final isImporting = import == ImportPhase.importing;
    final problem = switch (import) {
      ImportPhase.notAnExport => l10n.importNotAProgram,
      ImportPhase.failed => l10n.importFailed,
      _ => null,
    };
    // While a coach manages the plan, the lifter switches between programs
    // and shares them; making, bringing in and changing them is the coach's.
    final managed = watchPlanManager(ref) != null;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(l10n.programLibrary),
        // Links and files of plans: also here, where a lifter with no
        // program and no routines yet looks for a plan someone sent.
        actions: const [PlansMenu()],
      ),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => ref
            .watch(programLibraryProvider)
            .when(
              skipLoadingOnReload: true,
              data: (programs) => ListView(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  4,
                  16,
                  24,
                ).underBars(context),
                children: [
                  const ManagedPlanNote(padding: EdgeInsets.only(bottom: 12)),
                  if (programs.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        l10n.libraryEmpty,
                        textAlign: TextAlign.center,
                        style: AppText.bodyLg.copyWith(color: c.mu),
                      ),
                    ),
                  for (final (index, entry) in programs.indexed)
                    Padding(
                      padding: EdgeInsets.only(top: index == 0 ? 0 : 12),
                      child: _ProgramCard(
                        entry: entry,
                        active: programs
                            .where((program) => program.isActive)
                            .firstOrNull,
                      ),
                    ),
                  if (!managed)
                    const Padding(
                      padding: EdgeInsets.only(top: 24),
                      child: LibraryList(children: [ReadyMadeRow()]),
                    ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => LoadFailed(
                onRetry: () => ref.invalidate(programLibraryProvider),
              ),
            ),
      ),
      bottomNavigationBar: managed
          ? null
          : _LibraryActions(problem: problem, isImporting: isImporting),
    );
  }
}

/// Making a program and bringing one in from a file.
class _LibraryActions extends ConsumerWidget {
  const _LibraryActions({required this.problem, required this.isImporting});

  final String? problem;
  final bool isImporting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final problem = this.problem;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.bd)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (problem != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    problem,
                    style: AppText.bodySm.copyWith(color: c.rd),
                  ),
                ),
              OutlinedButton.icon(
                onPressed: () => createProgram(context, ref),
                icon: const Icon(Icons.add_rounded, size: 20),
                label: Text(l10n.editNewProgram),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: isImporting
                    ? null
                    : ref
                          .read(importControllerProvider.notifier)
                          .importFromFile,
                icon: const Icon(Icons.file_open_outlined, size: 20),
                label: Text(isImporting ? l10n.importing : l10n.importProgram),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _ProgramAction { use, edit, duplicate, share, link, delete }

class _ProgramCard extends ConsumerWidget {
  const _ProgramCard({required this.entry, required this.active});

  final StoredProgram entry;

  /// The program in use, if there is one.
  final StoredProgram? active;

  Future<void> _use(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final current = active?.program.name;
    final confirmed = await confirmAction(
      context,
      title: l10n.switchProgramTitle(l10n.plan(entry.program.name)),
      body: current == null
          ? l10n.switchProgramBodyFirst
          : l10n.switchProgramBody(l10n.plan(current)),
      confirmLabel: l10n.switchProgramConfirm,
    );
    if (!confirmed) return;
    await ref.read(libraryControllerProvider).switchTo(entry.program.id);
    if (context.mounted && context.canPop()) context.pop();
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmAction(
      context,
      title: l10n.deleteProgramTitle(l10n.plan(entry.program.name)),
      body: entry.workoutCount > 0
          ? l10n.deleteProgramBodyLogged(entry.workoutCount)
          : l10n.deleteProgramBody,
      confirmLabel: l10n.deleteProgramConfirm,
      isDestructive: true,
    );
    if (confirmed) {
      await ref.read(libraryControllerProvider).delete(entry.program.id);
    }
  }

  /// Which run of the program it is, and where the active one stands.
  List<String> _runTexts(AppLocalizations l10n, WidgetRef ref) {
    final active = entry.isActive ? ref.watch(runStateProvider).value : null;
    if (active != null && active.run.program.id == entry.program.id) {
      return runTexts(l10n, active);
    }
    return [
      if (entry.cycle case final cycle?)
        l10n.cycleLabel(planUnitOf(entry.program), cycle),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final program = entry.program;
    final summary = l10n.plan(program.shortDescription?.trim() ?? '');
    final weeks = program.weeks.isEmpty ? 1 : program.weeks.length;
    final trainingDays = trainingDaysOf(program);
    final managed = watchPlanManager(ref) != null;
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      borderColor: entry.isActive ? c.ac.withValues(alpha: 0.45) : null,
      onTap: entry.isActive ? null : () => _use(context, ref),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.plan(program.name),
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
              ),
              if (entry.isActive)
                TagPill(
                  l10n.programActive,
                  icon: Icons.check_rounded,
                  color: c.acd,
                  tint: c.acl,
                ),
              ActionSheetButton<_ProgramAction>(
                tooltip: l10n.programOptions,
                title: l10n.plan(program.name),
                onSelected: (action) => switch (action) {
                  _ProgramAction.use => _use(context, ref),
                  _ProgramAction.edit => context.push(
                    programEditorRoute(program.id),
                  ),
                  _ProgramAction.duplicate => duplicateStoredProgram(
                    context,
                    ref,
                    program,
                  ),
                  _ProgramAction.share => shareProgram(
                    context,
                    ref,
                    program.id,
                  ),
                  _ProgramAction.link => linkProgram(
                    context,
                    ref,
                    program.id,
                    l10n.plan(program.name),
                  ),
                  _ProgramAction.delete => _delete(context, ref),
                },
                actions: () => [
                  if (!entry.isActive)
                    SheetAction(
                      value: _ProgramAction.use,
                      icon: Icons.play_arrow_rounded,
                      label: l10n.useProgram,
                    ),
                  if (!managed) ...[
                    SheetAction(
                      value: _ProgramAction.edit,
                      icon: Icons.edit_outlined,
                      label: l10n.editEdit,
                    ),
                    SheetAction(
                      value: _ProgramAction.duplicate,
                      icon: Icons.copy_rounded,
                      label: l10n.editDuplicate,
                    ),
                  ],
                  SheetAction(
                    value: _ProgramAction.link,
                    icon: Icons.qr_code_2_rounded,
                    label: l10n.linkShare,
                  ),
                  SheetAction(
                    value: _ProgramAction.share,
                    icon: Icons.ios_share_rounded,
                    label: l10n.shareAction,
                  ),
                  if (!entry.isActive && !managed)
                    SheetAction(
                      value: _ProgramAction.delete,
                      icon: Icons.delete_outline_rounded,
                      label: l10n.deleteProgram,
                      isDestructive: true,
                    ),
                ],
              ),
            ],
          ),
          if (summary.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2, right: 8),
              child: Text(
                summary,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppText.bodySm.copyWith(color: c.mu),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 10, right: 8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                // A plain set of routines has no weeks to count.
                if (program.weeks.isNotEmpty)
                  TagPill(
                    planLengthText(
                      l10n,
                      weeks,
                      cycleDays: cycleDaysOf(program),
                    ),
                  ),
                TagPill(trainingDaysText(l10n, trainingDays)),
                if (program.version != null)
                  TagPill(l10n.programVersion(program.version!)),
                for (final text in _runTexts(l10n, ref)) TagPill(text),
                if (entry.workoutCount > 0)
                  TagPill(l10n.workoutCount(entry.workoutCount)),
              ],
            ),
          ),
          ProgramUpdateLine(
            program.id,
            padding: const EdgeInsets.only(top: 14, bottom: 2),
          ),
        ],
      ),
    );
  }
}
