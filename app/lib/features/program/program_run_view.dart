import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/prefs_provider.dart';
import '../../domain/settings/app_prefs.dart';
import '../../l10n/generated/app_localizations.dart';
import 'analysis/analysis_card.dart';
import 'analysis/analysis_subject.dart';
import 'plan_text.dart';
import 'program_overview_card.dart';
import 'run_state.dart';
import 'schedule_card.dart';
import 'week_card.dart';
import '../common/glass/glass.dart';
import '../coaching/coaching.dart';

/// The program in use: an overview, the schedule, and its weeks and days
/// with how far the lifter is.
class ProgramRunView extends ConsumerStatefulWidget {
  const ProgramRunView({required this.state, super.key});

  final RunState state;

  @override
  ConsumerState<ProgramRunView> createState() => _ProgramRunViewState();
}

class _ProgramRunViewState extends ConsumerState<ProgramRunView> {
  /// Weeks shown with their days; the week the run is in starts open.
  late final Set<int> _open = {widget.state.progress.currentWeek};
  final _currentWeekKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // The week the run is in comes into view on its own.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final current = _currentWeekKey.currentContext;
      if (current == null || widget.state.progress.currentWeek < 3) return;
      revealUnderBars(
        current,
        alignment: 0.15,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void didUpdateWidget(ProgramRunView old) {
    super.didUpdateWidget(old);
    // Another program or cycle: open the week that one is in.
    final run = widget.state.run, before = old.state.run;
    if (run.program.id != before.program.id || run.cycle != before.cycle) {
      _open
        ..clear()
        ..add(widget.state.progress.currentWeek);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final state = widget.state;
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final currentWeek = state.progress.currentWeek;
    final hasSchedule = state.run.program.schedule.isNotEmpty;
    // A plain set of routines has days and no weeks to speak of.
    final isPlain = state.run.program.weeks.isEmpty;
    const gap = SizedBox(height: 12);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28).underBars(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ManagedPlanNote(padding: EdgeInsets.only(bottom: 12)),
          ProgramOverviewCard(state: state),
          gap,
          AnalysisCard(subject: ProgramSubject(state.run.program)),
          if (prefs.showSchedule && hasSchedule) ...[
            gap,
            ScheduleCard(state: state),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
            child: Text(
              isPlain
                  ? l10n.editDays
                  : l10n.weeksTitle(planUnitOf(state.run.program)),
              style: AppText.section.copyWith(color: c.tx),
            ),
          ),
          for (var week = 1; week <= state.run.weekCount; week++)
            Padding(
              key: week == currentWeek ? _currentWeekKey : null,
              padding: const EdgeInsets.only(bottom: 10),
              child: WeekCard(
                state: state,
                week: week,
                isOpen: _open.contains(week),
                onToggle: () => setState(
                  () => _open.contains(week)
                      ? _open.remove(week)
                      : _open.add(week),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
