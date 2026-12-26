import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../coaching/coaching.dart';
import '../../common/glass/glass.dart';
import '../program_import.dart';
import '../program_run_view.dart';
import '../routines/routines_view.dart';
import '../run_manage_sheet.dart';
import '../run_state.dart';
import '../run_widgets.dart';
import '../sharing/plans_menu.dart';

/// The program the lifter follows, pushed from Workouts: its overview,
/// schedule, weeks and days, with the actions to edit it, switch to
/// another and manage the run. Without one, how to get one.
class ProgramPage extends ConsumerWidget {
  const ProgramPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final run = ref.watch(runStateProvider);
    final state = run.value;
    final managed = watchPlanManager(ref) != null;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(l10n.rtSegmentProgram),
        actions: [
          if (state != null && !managed)
            IconButton(
              key: const ValueKey('program_edit'),
              tooltip: l10n.editProgramTitle,
              onPressed: () =>
                  context.push(programEditorRoute(state.run.program.id)),
              icon: const Icon(Icons.edit_outlined),
            ),
          IconButton(
            tooltip: l10n.programLibrary,
            onPressed: () => context.push(programLibraryRoute),
            icon: const Icon(Icons.folder_copy_outlined),
          ),
          if (state != null)
            IconButton(
              key: const ValueKey('program_manage'),
              tooltip: l10n.manageProgram,
              onPressed: () => showRunManageSheet(context, ref, state),
              icon: const Icon(Icons.tune_rounded),
            ),
          PlansMenu(
            programId: state?.run.program.id,
            programName: state?.run.program.name,
          ),
        ],
      ),
      body: run.when(
        skipLoadingOnReload: true,
        data: (state) =>
            state == null ? const _NoProgram() : ProgramRunView(state: state),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            LoadFailed(onRetry: () => ref.invalidate(runStateProvider)),
      ),
    );
  }
}

/// No program in use: what a program is, then the ready-made ones, a
/// file to bring in, or one that is stored.
class _NoProgram extends ConsumerWidget {
  const _NoProgram();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final isImporting =
        ref.watch(importControllerProvider).phase == ImportPhase.importing;
    if (watchPlanManager(ref) != null) {
      // Nothing to choose: the coach brings the program.
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28).underBars(context),
        children: const [ManagedPlanNote()],
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28).underBars(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 40),
          Icon(Icons.event_note_rounded, size: 48, color: c.li),
          const SizedBox(height: 16),
          Text(
            l10n.noProgramTitle,
            textAlign: TextAlign.center,
            style: AppText.section.copyWith(color: c.tx),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.noProgramBody,
            textAlign: TextAlign.center,
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: () => context.push(templatesRoute),
            child: Text(l10n.noProgramBrowse),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: isImporting
                ? null
                : ref.read(importControllerProvider.notifier).importFromFile,
            child: Text(isImporting ? l10n.importing : l10n.importProgram),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => context.push(programLibraryRoute),
            child: Text(l10n.programLibrary),
          ),
        ],
      ),
    );
  }
}

/// All of the lifter's routines in their folders, pushed from Workouts.
class RoutinesPage extends ConsumerWidget {
  const RoutinesPage({this.at, super.key});

  /// The folder or the routine it opens at; its start when left out.
  final String? at;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final managed = watchPlanManager(ref) != null;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(l10n.rtSegmentRoutines),
        actions: [
          if (!managed)
            IconButton(
              key: const ValueKey('routines_new'),
              tooltip: l10n.rtNewRoutine,
              onPressed: () => context.push(routineEditorRoute()),
              icon: const Icon(Icons.add_rounded),
            ),
          const PlansMenu(),
        ],
      ),
      body: RoutinesView(at: at),
    );
  }
}
