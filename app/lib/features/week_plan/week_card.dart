import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/week_plan_providers.dart';
import '../../domain/week_plan/week_plan.dart';
import '../../l10n/generated/app_localizations.dart';
import '../program/program.dart';
import '../today/day_advice_providers.dart';
import 'day_sheet.dart';
import 'week_text.dart';
import '../common/shrink_text.dart';

/// The week on the home screen of a lifter who follows no program: the
/// seven days with what each holds, and today's routine to start in one
/// tap. Without a plan yet, the way to make one; without routines, nothing.
/// It keeps its own gap below, so nothing is left when it shows nothing.
class WeekPlanCard extends ConsumerWidget {
  const WeekPlanCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final week = ref.watch(weekStateProvider).value;
    if (week == null || week.routines.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: week.plan.isEmpty && !week.hasMoves
          ? const _PlanYourWeek()
          : _WeekCard(week: week),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.week});

  final WeekState week;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SurfaceCard(
      key: const Key('week_plan_card'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Eyebrow(l10n.weekThisWeek),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => context.push(weekPlanRoute),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: c.acd,
                ),
                child: Text(l10n.weekEdit),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (final day in week.schedule)
                Expanded(
                  child: _DayCell(week: week, day: day),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _TodayRow(week: week),
        ],
      ),
    );
  }
}

/// One day of the strip: its short name, its date and a mark for what it
/// holds. Today stands out.
class _DayCell extends ConsumerWidget {
  const _DayCell({required this.week, required this.day});

  final WeekState week;
  final PlannedDay day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final isToday = day.day == week.today;
    final isPast = day.day.isBefore(week.today);
    final trained = week.isTrained(day.day);
    final mark = trained
        ? c.gr
        : day.isRest
        ? Colors.transparent
        : day.isMoved
        ? c.am
        : c.ac;
    return Semantics(
      button: true,
      label:
          '${weekdayName(l10n, day.day.weekday)}, '
          '${dayWorkoutName(l10n, week, day)}',
      child: InkWell(
        key: Key('week_day_${day.day.weekday}'),
        borderRadius: BorderRadius.circular(AppRadii.field),
        onTap: () => showDaySheet(context, ref, week, day),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isToday ? c.acl : null,
            borderRadius: BorderRadius.circular(AppRadii.field),
          ),
          child: Column(
            children: [
              ShrinkText(
                dayShortName(l10n, day.day.weekday),
                alignment: Alignment.center,
                style: AppText.caption.copyWith(color: isToday ? c.acd : c.mu),
              ),
              const SizedBox(height: 2),
              Text(
                '${day.day.day}',
                style: AppText.cardTitleSm.copyWith(
                  color: isPast && !trained ? c.mu : c.tx,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: mark, shape: BoxShape.circle),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What today holds, with its start button.
class _TodayRow extends ConsumerWidget {
  const _TodayRow({required this.week});

  final WeekState week;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final today = week.todayPlan;
    final routine = week.routineOf(today);
    // Trained today, unless today's lifting is still due: a run alone
    // leaves the routine planned today to start, as everywhere else.
    final due = ref.watch(smartEntryProvider).advice.why;
    final trained = week.isTrained(week.today) && due != AdviceWhy.plannedToday;
    final detail = trained ? l10n.weekDoneToday : movedLabel(l10n, today);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          IconTile(
            trained
                ? Icons.check_rounded
                : routine == null
                ? Icons.bedtime_outlined
                : Icons.fitness_center_rounded,
            color: trained ? c.gr : null,
            tint: trained ? c.grl : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow(l10n.weekToday),
                const SizedBox(height: 3),
                Text(
                  routine?.name ?? l10n.weekRestDay,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
                if (detail != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    style: AppText.caption.copyWith(
                      color: trained ? c.gr : c.am,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (routine != null && !trained) ...[
            const SizedBox(width: 8),
            FilledButton(
              key: const Key('week_start_today'),
              onPressed: () => startFreeWorkout(context, ref, routine: routine),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
              child: Text(l10n.weekStart),
            ),
          ],
        ],
      ),
    );
  }
}

/// A lifter with routines but no week yet: the way to plan one.
class _PlanYourWeek extends StatelessWidget {
  const _PlanYourWeek();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SurfaceCard(
      key: const Key('week_plan_prompt'),
      onTap: () => context.push(weekPlanRoute),
      child: Row(
        children: [
          const IconTile(Icons.calendar_month_rounded),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.weekPlanYourWeek,
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.weekPlanYourWeekHint,
                  style: AppText.caption.copyWith(color: c.mu),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 20, color: c.li),
        ],
      ),
    );
  }
}
