import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/coaching/coach_overview.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../program/run_widgets.dart';

/// "Today", or the weekday and date of [day].
String dayLabel(AppLocalizations l10n, CalendarDay day, CalendarDay today) =>
    day == today
    ? l10n.weekToday
    : DateFormat.MMMEd(l10n.localeName).format(day.at(12, 0));

/// The program line of a client: name and week, or none running.
String programLine(AppLocalizations l10n, ClientProgram? program) {
  if (program == null) return l10n.coachNoProgram;
  if (program.startsOn case final day?) {
    return l10n.coachProgramStarts(
      l10n.plan(program.name),
      DateFormat.MMMEd(l10n.localeName).format(day.at(12, 0)),
    );
  }
  final weeks = program.weeks;
  return weeks == null
      ? l10n.coachProgramWeekOpen(l10n.plan(program.name), program.week)
      : l10n.coachProgramWeek(l10n.plan(program.name), program.week, weeks);
}

String weekLine(AppLocalizations l10n, ClientWeek week) => week.planned == 0
    ? l10n.coachWeekDoneUnplanned(week.done)
    : l10n.coachWeekDone(week.done, week.planned);

/// One client in the coach's list: name, program and where it stands, this
/// week against the plan, records and the last workout.
class ClientSummaryCard extends StatelessWidget {
  const ClientSummaryCard({
    required this.summary,
    required this.today,
    this.onTap,
    super.key,
  });

  final ClientSummary summary;
  final CalendarDay today;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final last = summary.lastWorkout;
    final secondary = AppText.secondary.copyWith(color: c.mu);
    return SurfaceCard(
      key: ValueKey('coach_client_${summary.client.userId}'),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  summary.client.name,
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
              ),
              if (onTap != null)
                Icon(Icons.chevron_right_rounded, color: c.mu, size: 20),
            ],
          ),
          const SizedBox(height: 4),
          Text(programLine(l10n, summary.program), style: secondary),
          _ProgramPills(program: summary.program),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              TagPill(weekLine(l10n, summary.week), color: c.acd, tint: c.acl),
              if (summary.week.records > 0)
                TagPill(
                  l10n.coachRecords(summary.week.records),
                  icon: Icons.emoji_events_outlined,
                  color: c.am,
                  tint: c.aml,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            last == null
                ? l10n.coachNoWorkoutYet
                : l10n.coachLastWorkout(
                    l10n.routineName(last.title),
                    dayLabel(l10n, CalendarDay.of(last.startedAt), today),
                  ),
            style: AppText.bodySm.copyWith(color: c.tx),
          ),
        ],
      ),
    );
  }
}

class _ProgramPills extends StatelessWidget {
  const _ProgramPills({required this.program});

  final ClientProgram? program;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final run = program;
    if (run == null || !(run.paused || run.endsSoon)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        spacing: 8,
        children: [
          if (run.paused) TagPill(l10n.coachProgramPaused),
          if (run.endsSoon)
            TagPill(l10n.coachProgramEndsSoon, color: c.rd, tint: c.rdl),
        ],
      ),
    );
  }
}
