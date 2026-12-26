import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../domain/plan/edit/plan_problems.dart';
import '../../../domain/plan/edit/program_edit.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../program_library_state.dart';
import '../run_actions.dart';
import '../run_state.dart';
import '../analysis/analysis_card.dart';
import '../analysis/analysis_subject.dart';
import '../run_widgets.dart';
import 'edit_session.dart';
import 'editor_parts.dart';
import 'program_days_section.dart';
import 'program_plan_sections.dart';
import '../../coaching/coaching.dart';
import '../../common/glass/glass.dart';
import '../../common/unsaved_changes.dart';
import '../../common/notice/notice.dart';
import '../../common/effort_shown.dart';
import 'effort_tracking_picker.dart';

/// The editor of a stored program: what it is called, its days, its weeks
/// and its schedule. Nothing is stored before the lifter saves; a program
/// that is not the one in use can be started from here.
class ProgramEditorScreen extends ConsumerWidget {
  const ProgramEditorScreen({required this.programId, super.key});

  final String programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (watchPlanManager(ref) != null) {
      return ManagedPlanScreen(title: l10n.editProgramTitle);
    }
    final provider = editSessionProvider(programId);
    final session = ref.watch(provider);
    final loaded = session.value;
    if (loaded != null) return _ProgramEditor(session: loaded);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.editProgramTitle)),
      body: session.isLoading
          ? const Center(child: CircularProgressIndicator())
          : LoadFailed(onRetry: () => ref.invalidate(provider)),
    );
  }
}

class _ProgramEditor extends ConsumerStatefulWidget {
  const _ProgramEditor({required this.session});

  final EditSession session;

  @override
  ConsumerState<_ProgramEditor> createState() => _ProgramEditorState();
}

class _ProgramEditorState extends ConsumerState<_ProgramEditor> {
  /// The week whose version of the days is shown; the one the lifter is
  /// in to begin with.
  late int _week = widget.session.lastTrainedWeek;
  var _showErrors = false;

  EditSession get _session => widget.session;

  EditSessionController get _controller =>
      ref.read(editSessionProvider(_session.program.id).notifier);

  String _problemText(AppLocalizations l10n, PlanProblem problem) =>
      switch (problem) {
        PlanProblem.programNameMissing => l10n.editProblemProgramName,
        PlanProblem.dayNameMissing => l10n.editProblemDayName,
        PlanProblem.noDays => l10n.editProblemNoDays,
        _ => l10n.editCannotSave,
      };

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final wasActive = _session.isActive;
    final problems = _session.problems;
    if (problems.isNotEmpty) {
      setState(() => _showErrors = true);
      return showEditorMessage(
        context,
        _problemText(l10n, problems.first),
        kind: NoticeKind.error,
      );
    }
    await _controller.save();
    if (!mounted) return;
    // The plan in use is done with; another one may be started next.
    if (wasActive) return closeEditor(context);
    showEditorMessage(context, l10n.editSaved);
  }

  Future<void> _discard() async {
    if (await confirmDiscard(context)) _controller.discard();
  }

  /// Leaves the editor; with changes not saved, asks first whether to
  /// save them, drop them or stay.
  Future<void> _leave() async {
    if (!_session.isDirty) {
      _controller.discard();
      return closeEditor(context);
    }
    final choice = await askUnsavedChanges(context);
    if (!mounted) return;
    switch (choice) {
      case UnsavedChoice.keepEditing:
        return;
      case UnsavedChoice.save:
        // What cannot be saved yet is shown, and the editor stays.
        if (_session.problems.isNotEmpty) return _save();
        await _controller.save();
      case UnsavedChoice.discard:
        _controller.discard();
    }
    if (mounted) closeEditor(context);
  }

  Future<void> _reset() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmAction(
      context,
      title: l10n.editResetTitle,
      body: l10n.editResetBody,
      confirmLabel: l10n.editResetConfirm,
      isDestructive: true,
    );
    if (confirmed) _controller.resetToImported();
  }

  /// Makes this program the one the lifter follows.
  Future<void> _use() async {
    final l10n = AppLocalizations.of(context);
    final current = ref.read(runStateProvider).value?.run.program.name;
    final confirmed = await confirmAction(
      context,
      title: l10n.switchProgramTitle(_session.program.name),
      body: current == null
          ? l10n.switchProgramBodyFirst
          : l10n.switchProgramBody(current),
      confirmLabel: l10n.switchProgramConfirm,
    );
    if (!confirmed) return;
    await ref.read(libraryControllerProvider).switchTo(_session.program.id);
    if (mounted) context.go(programRoute);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final session = _session;
    final program = session.program;
    final week = _week.clamp(1, session.weekCount);
    final nameMissing = _showErrors && program.name.trim().isEmpty;
    return PopScope(
      canPop: !session.isDirty,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _leave();
      },
      child: PageScaffold(
        extendBodyBehindAppBar: true,
        appBar: GlassAppBar(
          leading: IconButton(
            tooltip: l10n.editClose,
            onPressed: _leave,
            icon: const Icon(Icons.close_rounded),
          ),
          title: Text(
            l10n.editProgramTitle,
            style: AppText.cardTitleSm.copyWith(color: c.mu),
          ),
        ),
        body: Builder(
          // Below the scaffold: its context knows the room the bars take.
          builder: (context) => EffortShown(
            isShown: effortShownFor(ref, program.effort),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                16,
                4,
                16,
                28,
              ).underBars(context),
              children: [
                DraftField(
                  label: l10n.editProgramName,
                  value: program.name,
                  errorText: nameMissing ? l10n.editNameRequired : null,
                  onChanged: (text) => _controller.edit(
                    (program) => renameProgram(program, text),
                  ),
                ),
                const SizedBox(height: 12),
                DraftField(
                  label: l10n.editProgramSummary,
                  value: program.shortDescription ?? '',
                  hint: l10n.editProgramSummaryHint,
                  maxLines: 3,
                  onChanged: (text) => _controller.edit(
                    (program) => describeProgram(
                      program,
                      shortDescription: text,
                      description: program.description ?? '',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DraftField(
                  label: l10n.editProgramDescription,
                  value: program.description ?? '',
                  hint: l10n.editProgramDescriptionHint,
                  maxLines: 6,
                  onChanged: (text) => _controller.edit(
                    (program) => describeProgram(
                      program,
                      shortDescription: program.shortDescription ?? '',
                      description: text,
                    ),
                  ),
                ),
                ProgramDaysSection(
                  session: session,
                  week: week,
                  onWeekChanged: (week) => setState(() => _week = week),
                ),
                ProgramWeeksSection(session: session),
                ProgramScheduleSection(session: session),
                const SizedBox(height: 24),
                EffortTrackingPicker(
                  value: program.effort,
                  onChanged: (effort) =>
                      _controller.edit((program) => program.withEffort(effort)),
                ),
                const SizedBox(height: 24),
                AnalysisCard(
                  subject: ProgramSubject(program),
                  showsEmpty: true,
                ),
                if (session.canReset)
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: TextButton.icon(
                      onPressed: _reset,
                      style: TextButton.styleFrom(foregroundColor: c.mu),
                      icon: const Icon(Icons.restore_rounded, size: 20),
                      label: Text(l10n.editReset),
                    ),
                  ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: EditorBar(
          children: session.isDirty
              ? [
                  OutlinedButton(
                    onPressed: _discard,
                    child: Text(l10n.editDiscard),
                  ),
                  FilledButton(onPressed: _save, child: Text(l10n.actionSave)),
                ]
              : [
                  if (session.isActive)
                    FilledButton(onPressed: null, child: Text(l10n.actionSave))
                  else
                    FilledButton(
                      onPressed: session.problems.isEmpty ? _use : null,
                      child: Text(l10n.useProgram),
                    ),
                ],
        ),
      ),
    );
  }
}
