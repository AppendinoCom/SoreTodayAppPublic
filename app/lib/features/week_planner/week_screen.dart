import '../../data/coaching/day_note_providers.dart';
import '../../domain/coaching/day_note.dart';
import '../coaching/day_note_card.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/week_planner/day_planning.dart';
import '../../l10n/generated/app_localizations.dart';
import '../coaching/coaching.dart';
import '../common/glass/glass.dart';
import '../program/program.dart';
import 'forecast_providers.dart';
import 'planner_day_sheet.dart';
import 'proposal_card.dart';
import 'proposal_providers.dart';
import 'planner_providers.dart';
import 'planner_setup_sheet.dart';
import 'week_widgets.dart';
import 'activity_sheet.dart';
import 'week_switcher.dart';
import '../common/notice/notice.dart';

/// The whole week in one view: lifting, cardio and rest, each day with
/// where it stands, and the week's totals against the plan. Until the
/// lifter sets the planner up it welcomes them; until they accept, it
/// shows the planner's proposal. Arrows go to the weeks before and
/// after, to plan ahead or see what was done.
class PlannedWeekScreen extends ConsumerWidget {
  const PlannedWeekScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = CalendarDay.of(ref.watch(clockProvider)());
    final monday = weekAt(today, ref.watch(weekOffsetProvider));
    final week = ref.watch(plannedWeekAtProvider(monday));
    final managed = watchPlanManager(ref) != null;
    final welcome =
        !managed &&
        week != null &&
        week.isCurrent &&
        !week.setup.hasSettings &&
        !week.isAccepted;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(l10n.wpTitle),
        actions: [
          if (week != null && !welcome && !managed)
            IconButton(
              key: const ValueKey('wp_settings'),
              tooltip: l10n.wpSettings,
              icon: const Icon(Icons.tune_rounded),
              onPressed: () => showPlannerSetup(context, week.setup),
            ),
        ],
      ),
      body: switch (week) {
        null => const Center(child: CircularProgressIndicator()),
        _ when welcome => _Welcome(week: week),
        _ => _Week(week: week),
      },
    );
  }
}

class _Week extends ConsumerWidget {
  const _Week({required this.week});

  final PlannedWeek week;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final actions = ref.read(plannerActionsProvider);
    final current = week.isCurrent;
    final managed = watchPlanManager(ref) != null;
    final forecast = current ? ref.watch(shownForecastProvider) : null;
    final proposals = current && !managed
        ? ref.watch(programProposalsProvider)
        : null;
    final monday = week.days.first;
    final notes =
        ref.watch(dayNotesBetweenProvider((monday, week.days.last))).value ??
        const <DayNote>[];
    return ListView(
      key: const ValueKey('wp_week'),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28).underBars(context),
      children: [
        WeekSwitcher(monday: monday, today: week.today),
        const SizedBox(height: 8),
        const ManagedPlanNote(padding: EdgeInsets.only(bottom: 16)),
        if (current && !week.isAccepted && !managed) ...[
          SurfaceCard(
            color: c.acl,
            borderColor: c.ac.withValues(alpha: 0.4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.wpProposalNote,
                  style: AppText.bodySm.copyWith(color: c.tx),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  key: const ValueKey('wp_accept'),
                  onPressed: () => actions.accept(week.proposal),
                  child: Text(l10n.wpAccept),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        WeekTotalsCard(
          totals: week.totals,
          title: current ? null : weekRangeText(l10n, monday),
        ),
        const SizedBox(height: 16),
        for (final day in week.days) ...[
          WeekDayRow(
            week: week,
            day: day,
            forecast: forecast?[day],
            onTap: () => showPlannerDay(context, day),
          ),
          const SizedBox(height: 8),
          for (final note in notesOfDay(notes, day)) ...[
            DayNoteLine(note: note),
            const SizedBox(height: 8),
          ],
          if (proposals?.firstOrNull case final p? when p.slot.day == day) ...[
            ProposalCard(proposal: p),
            const SizedBox(height: 8),
          ],
        ],
        if (!managed)
          OutlinedButton.icon(
            key: const ValueKey('wp_add_activity'),
            onPressed: () => showActivitySheet(
              context,
              day: current || monday.isBefore(week.today) ? null : monday,
            ),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.paAdd),
          ),
        const SizedBox(height: 4),
        if (current && week.isAccepted && !managed)
          TextButton.icon(
            key: const ValueKey('wp_regenerate'),
            onPressed: () async {
              await actions.regenerate();
              if (!context.mounted) return;
              Notices.of(context).show(l10n.wpRegenerated);
            },
            icon: const Icon(Icons.autorenew_rounded),
            label: Text(l10n.wpRegenerate),
          ),
      ],
    );
  }
}

/// What the planner does, and one button to set it up.
class _Welcome extends StatelessWidget {
  const _Welcome({required this.week});

  final PlannedWeek week;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    Widget point(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(icon, color: c.ac),
          const SizedBox(width: 14),
          Expanded(
            child: Text(text, style: AppText.bodySm.copyWith(color: c.tx)),
          ),
        ],
      ),
    );
    return ListView(
      key: const ValueKey('wp_welcome'),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28).underBars(context),
      children: [
        Icon(Icons.calendar_view_week_rounded, size: 48, color: c.ac),
        const SizedBox(height: 16),
        Text(l10n.wpWelcomeTitle, style: AppText.section.copyWith(color: c.tx)),
        const SizedBox(height: 8),
        Text(l10n.wpWelcomeBody, style: AppText.bodySm.copyWith(color: c.mu)),
        const SizedBox(height: 24),
        point(Icons.fitness_center_rounded, l10n.wpWelcomeStrength),
        point(Icons.directions_run_rounded, l10n.wpWelcomeCardio),
        point(Icons.bedtime_outlined, l10n.wpWelcomeRest),
        const SizedBox(height: 12),
        FilledButton(
          key: const ValueKey('wp_welcome_start'),
          onPressed: () => showPlannerSetup(context, week.setup),
          child: Text(l10n.wpWelcomeStart),
        ),
      ],
    );
  }
}
