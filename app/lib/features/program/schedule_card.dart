import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../domain/model/program.dart';
import '../../domain/plan/week_schedule.dart';
import '../../domain/run/day_status.dart';
import '../../l10n/generated/app_localizations.dart';
import 'plan_text.dart';
import 'run_state.dart';
import 'run_widgets.dart';
import '../common/shrink_text.dart';

/// The program's weekly schedule: which day falls on which weekday, with
/// where each stands in the week the run is in.
class ScheduleCard extends StatelessWidget {
  const ScheduleCard({required this.state, super.key});

  final RunState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final week = state.progress.currentWeek;
    final schedule = scheduleOfWeek(state.run.program, week);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Eyebrow(l10n.weeklySchedule)),
              Text(
                l10n.planWeek(planUnitOf(state.run.program), week),
                style: AppText.secondary.copyWith(
                  color: c.mu,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // A rotation longer than a week takes one row per seven days.
          for (var start = 0; start < schedule.length; start += 7)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  for (final entry in schedule.skip(start).take(7))
                    Expanded(
                      child: _ScheduleCell(
                        state: state,
                        week: week,
                        entry: entry,
                      ),
                    ),
                  // A last row that is not full keeps its cells in step.
                  for (var i = schedule.length - start; i < 7; i++)
                    const Spacer(),
                ],
              ),
            ),
          for (final entry in schedule)
            if (entry.dayId != null && _isInWeek(week, entry.dayId!))
              _ScheduleRow(state: state, week: week, entry: entry),
        ],
      ),
    );
  }

  bool _isInWeek(int week, String dayId) =>
      state.run.program.days.any((day) => day.id == dayId) &&
      state.progress.isInWeek(week, dayId);
}

DayStatus _statusOf(RunState state, int week, ScheduleEntry entry) {
  final dayId = entry.dayId;
  final isKnown =
      dayId != null && state.run.program.days.any((day) => day.id == dayId);
  return isKnown ? state.progress.statusOf(week, dayId) : DayStatus.rest;
}

class _ScheduleCell extends StatelessWidget {
  const _ScheduleCell({
    required this.state,
    required this.week,
    required this.entry,
  });

  final RunState state;
  final int week;
  final ScheduleEntry entry;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context).localeName;
    return Column(
      children: [
        ShrinkText(
          weekdayShort(entry.weekday, locale),
          alignment: Alignment.center,
          style: AppText.tab.copyWith(color: context.c.mu),
        ),
        const SizedBox(height: 6),
        StatusDot(_statusOf(state, week, entry), size: 26),
      ],
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({
    required this.state,
    required this.week,
    required this.entry,
  });

  final RunState state;
  final int week;
  final ScheduleEntry entry;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final locale = AppLocalizations.of(context).localeName;
    final isDone = _statusOf(state, week, entry) == DayStatus.done;
    return InkWell(
      onTap: () => context.push(programDayRoute(week, entry.dayId!)),
      borderRadius: BorderRadius.circular(AppRadii.field),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              child: Text(
                weekdayShort(entry.weekday, locale),
                style: AppText.caption.copyWith(
                  color: isDone ? c.gr : c.mu,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              child: Text(
                state.progress.plan(week, entry.dayId!).name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.bodySm.copyWith(color: isDone ? c.mu : c.tx),
              ),
            ),
            if (isDone) Icon(Icons.check_rounded, size: 16, color: c.gr),
          ],
        ),
      ),
    );
  }
}
