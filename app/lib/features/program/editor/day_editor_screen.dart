import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/model/routine.dart';
import '../../../domain/plan/edit/edit_reach.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'edit_session.dart';
import 'reach_sheet.dart';
import 'routine_draft_editor.dart';
import '../../coaching/coaching.dart';
import '../../common/glass/glass.dart';

/// The editor of one day of a program as it reads in one week: its name
/// and its exercises with their sets.
///
/// Opened on its own it stores what the lifter did when they save. Opened
/// from the program editor ([isNested]) it hands the day back to that
/// editor's draft, and the program is stored from there.
class DayEditorScreen extends ConsumerWidget {
  const DayEditorScreen({
    required this.programId,
    required this.weekNumber,
    required this.dayId,
    this.isNested = false,
    super.key,
  });

  final String programId;
  final int weekNumber;
  final String dayId;
  final bool isNested;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (watchPlanManager(ref) != null) {
      return ManagedPlanScreen(title: l10n.editProgramTitle);
    }
    final provider = editSessionProvider(programId);
    final session = ref.watch(provider).value;
    final hasDay =
        session != null &&
        weekNumber >= 1 &&
        weekNumber <= session.weekCount &&
        session.program.days.any((day) => day.id == dayId);
    if (hasDay) {
      return _DayEditor(
        session: session,
        weekNumber: weekNumber,
        dayId: dayId,
        isNested: isNested,
      );
    }
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(),
      body: ref.watch(provider).isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(child: Text(l10n.dayNotFound, style: AppText.bodyLg)),
    );
  }
}

class _DayEditor extends ConsumerWidget {
  const _DayEditor({
    required this.session,
    required this.weekNumber,
    required this.dayId,
    required this.isNested,
  });

  final EditSession session;
  final int weekNumber;
  final String dayId;
  final bool isNested;

  /// Asks how far the change reaches and hands the day to the program's
  /// draft; on its own it stores the program too.
  Future<DraftSave> _save(
    BuildContext context,
    WidgetRef ref,
    Routine draft,
  ) async {
    final l10n = AppLocalizations.of(context);
    final choices = reachChoices(
      week: weekNumber,
      weekCount: session.weekCount,
    );
    final reach = choices.isEmpty
        ? EditReach.everyWeek
        : await showReachSheet(
            context,
            week: weekNumber,
            weekCount: session.weekCount,
            isRunning: session.isActive,
            confirmLabel: isNested ? l10n.editDone : l10n.actionSave,
          );
    if (reach == null) return DraftSave.cancelled;
    final controller = ref.read(
      editSessionProvider(session.program.id).notifier,
    )..applyDay(weekNumber, dayId, draft, reach);
    final isStored = isNested || await controller.save();
    return isStored ? DraftSave.stored : DraftSave.failed;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final label = session.hasWeeks
        ? session.program.weeks[weekNumber - 1].label
        : null;
    return RoutineDraftEditor(
      // The day as the run shows it in this week, swaps included.
      opened: session.day(weekNumber, dayId),
      texts: DraftEditorTexts(
        title: session.hasWeeks
            ? [l10n.weekTitle(weekNumber), ?label].join(' · ')
            : l10n.editDayTitle,
        nameLabel: l10n.editDayName,
        saveLabel: isNested ? l10n.editDone : l10n.actionSave,
        emptyBody: l10n.editDayEmptyBody,
      ),
      onSave: (draft) => _save(context, ref, draft),
      isProgramDay: true,
      programEffort: session.program.effort,
    );
  }
}
