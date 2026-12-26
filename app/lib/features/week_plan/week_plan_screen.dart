import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/routine_folder_providers.dart';
import '../../data/week_plan_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../coaching/coaching.dart';
import '../common/option_sheet.dart';
import '../program/program.dart';
import 'week_text.dart';
import '../common/glass/glass.dart';

/// The standing week: a routine for each day the lifter trains, the other
/// days rest. Moving a workout on the home screen changes only one week;
/// this changes every week from now on.
class WeekPlanScreen extends ConsumerWidget {
  const WeekPlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final week = ref.watch(weekStateProvider);
    final run = ref.watch(runStateProvider).value;
    final followsProgram = run != null && !run.run.isPaused;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.weekPlanTitle)),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => week.when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) =>
              LoadFailed(onRetry: () => ref.invalidate(weekStateProvider)),
          data: (week) => ListView(
            padding: const EdgeInsets.fromLTRB(
              20,
              8,
              20,
              28,
            ).underBars(context),
            children: [
              const ManagedPlanNote(padding: EdgeInsets.only(bottom: 16)),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
                child: Text(
                  l10n.weekEditorHint,
                  style: AppText.bodySm.copyWith(color: c.mu),
                ),
              ),
              SurfaceCard(
                key: const ValueKey('week_plan_open_planner'),
                onTap: () => context.push(plannedWeekRoute),
                child: Row(
                  children: [
                    Icon(Icons.calendar_view_week_rounded, color: c.ac),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.wpOpen,
                        style: AppText.cardTitleSm.copyWith(color: c.tx),
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: c.mu),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (followsProgram) ...[
                SurfaceCard(
                  color: c.aml,
                  borderColor: c.am.withValues(alpha: 0.3),
                  child: Text(
                    l10n.weekProgramNote,
                    style: AppText.bodySm.copyWith(color: c.tx),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (week.routines.isEmpty)
                const _NoRoutines()
              else ...[
                _Days(week: week),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
                  child: Text(
                    l10n.weekTrainingDays(week.plan.trainingDays),
                    style: AppText.secondary.copyWith(color: c.mu),
                  ),
                ),
                if (week.plan.trainingDays > 0) ...[
                  const SizedBox(height: 16),
                  AnalysisCard(
                    subject: WeekPlanSubject(week.plan, week.routines),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Monday to Sunday, each with its routine or "Rest day".
class _Days extends ConsumerWidget {
  const _Days({required this.week});

  final WeekState week;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var weekday = 1; weekday <= 7; weekday++) ...[
            if (weekday > 1) Divider(height: 1, indent: 16, color: c.divider),
            _DayRow(week: week, weekday: weekday),
          ],
        ],
      ),
    );
  }
}

class _DayRow extends ConsumerWidget {
  const _DayRow({required this.week, required this.weekday});

  final WeekState week;
  final int weekday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final routineId = week.plan.routineOn(weekday);
    final routine = routineId == null ? null : week.routines[routineId];
    final managed = watchPlanManager(ref) != null;
    final folders = ref.watch(routineFolderNamesProvider);
    return InkWell(
      key: Key('week_plan_day_$weekday'),
      onTap: managed ? null : () => _pick(context, ref, folders),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            SizedBox(
              width: 104,
              child: Text(
                weekdayTitle(l10n, weekday),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.cardTitleSm.copyWith(color: c.tx),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                routine?.name ?? l10n.weekRestDay,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: AppText.bodySm.copyWith(
                  color: routine == null ? c.li : c.acd,
                  fontWeight: routine == null
                      ? FontWeight.w400
                      : FontWeight.w600,
                ),
              ),
            ),
            if (!managed) ...[
              const SizedBox(width: 6),
              Icon(Icons.chevron_right_rounded, size: 20, color: c.li),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    Map<String, String> folders,
  ) async {
    final l10n = AppLocalizations.of(context);
    final current = week.plan.routineOn(weekday);
    final chosen = await showOptionSheet<String>(
      context,
      title: weekdayTitle(l10n, weekday),
      noneLabel: l10n.weekRestDay,
      selected: {?current},
      groups: [
        SheetOptionGroup([
          for (final routine in week.routines.values)
            SheetOption(
              routine.id,
              l10n.routineName(routine.name),
              detail: folders[routine.id],
            ),
        ], title: l10n.weekRoutines),
      ],
    );
    if (chosen == null) return;
    await ref.read(weekPlanActionsProvider).setDay(weekday, chosen.firstOrNull);
  }
}

class _NoRoutines extends ConsumerWidget {
  const _NoRoutines();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.weekNoRoutines,
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
          if (watchPlanManager(ref) == null) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => context.push(routineEditorRoute()),
              child: Text(l10n.rtNewRoutine),
            ),
          ],
        ],
      ),
    );
  }
}
