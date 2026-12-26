import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/week_planner/day_planning.dart';
import '../../domain/week_planner/planned_session.dart';
import '../../l10n/generated/app_localizations.dart';
import '../coaching/coaching.dart';
import '../common/option_sheet.dart';
import '../../domain/week_planner/week_progress.dart';
import 'activity_sheet.dart';
import 'planner_providers.dart';
import 'planner_start.dart';
import 'planner_text.dart';
import 'week_widgets.dart';

/// A day of any week: what it holds and why, what was done on it, and
/// one way to plan it ([planningFor]): the day itself from today on, else
/// the next day of its weekday. Items of this week can be started, moved
/// or removed and the day swapped with another; changing the planner's
/// proposal keeps it as the week's plan.
Future<void> showPlannerDay(BuildContext context, CalendarDay day) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => _DaySheet(day: day),
    );

class _DaySheet extends ConsumerWidget {
  const _DaySheet({required this.day});

  final CalendarDay day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final week = ref.watch(plannedWeekAtProvider(day.weekStart));
    if (week == null) return const SizedBox(height: 200);
    final items = week.on(day);
    final planning = planningFor(day, week.today);
    final managed = watchPlanManager(ref) != null;
    final editable = !managed && week.isCurrent && planning is PlanThisDay;
    final did = didText(l10n, week.actuals[day]);
    return ListView(
      key: const ValueKey('wp_day_sheet'),
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        Text(dayLong(l10n, day), style: AppText.section.copyWith(color: c.tx)),
        const SizedBox(height: 12),
        if (did != null && !day.isAfter(week.today)) ...[
          Text(
            did,
            key: const ValueKey('wp_day_did'),
            style: AppText.bodySm.copyWith(color: c.tx),
          ),
          const SizedBox(height: 10),
        ],
        if (items.isEmpty && did == null)
          Text(l10n.wpNothing, style: AppText.bodySm.copyWith(color: c.mu)),
        for (final item in items) ...[
          _ItemCard(item: item, week: week, editable: editable),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 4),
        if (managed) const ManagedPlanNote() else ..._plan(context, planning),
        if (editable) _swap(context, ref, week),
      ],
    );
  }

  /// The one action that plans: this day, or the next of its weekday
  /// once this one is over.
  List<Widget> _plan(BuildContext context, DayPlanning planning) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return [
      if (planning is PlanNextOfWeekday) ...[
        Text(
          l10n.wpDayOver(plannerWeekdayLong(l10n, planning.target)),
          style: AppText.secondary.copyWith(color: c.mu),
        ),
        const SizedBox(height: 10),
      ],
      FilledButton.icon(
        key: const ValueKey('wp_plan_day'),
        onPressed: () => showActivitySheet(context, day: planning.target),
        icon: const Icon(Icons.add_rounded),
        label: Text(
          planning is PlanThisDay
              ? l10n.wpPlanDay
              : l10n.wpPlanOn(dayLong(l10n, planning.target)),
        ),
      ),
    ];
  }

  Widget _swap(BuildContext context, WidgetRef ref, PlannedWeek week) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      key: const ValueKey('wp_swap'),
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.swap_vert_rounded),
      title: Text(l10n.wpSwap),
      onTap: () async {
        final other = await _pickDay(context, week, l10n.wpSwapTitle);
        if (other != null) {
          await ref.read(plannerActionsProvider).swap(day, other);
        }
      },
    );
  }

  Future<CalendarDay?> _pickDay(
    BuildContext context,
    PlannedWeek week,
    String title,
  ) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showOptionSheet<CalendarDay>(
      context,
      title: title,
      groups: [
        SheetOptionGroup([
          for (final other in week.days)
            if (!other.isBefore(week.today) && other != day)
              SheetOption(other, dayLong(l10n, other)),
        ]),
      ],
    );
    return picked?.firstOrNull;
  }
}

/// One item of the day with why it is there and what can be done with it.
class _ItemCard extends ConsumerWidget {
  const _ItemCard({
    required this.item,
    required this.week,
    required this.editable,
  });

  final PlannedSession item;
  final PlannedWeek week;
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final reason = item.reason;
    final actions = ref.read(plannerActionsProvider);
    final status = week.status(item);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 6),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadii.cardSm),
        border: Border.all(color: c.bd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PlannedItemLine(item: item, status: status),
          if (reason != null)
            Padding(
              padding: const EdgeInsets.only(top: 4, right: 6),
              child: Text(
                reasonText(l10n, reason),
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            ),
          if (item.fixed && !item.day.isBefore(week.today) ||
              item.fixed && status != PlannedStatus.done)
            _OwnActions(item: item, week: week, status: status)
          else if (!item.isRest)
            Wrap(
              spacing: 4,
              children: [
                if (week.isCurrent &&
                    canStart(item, week) &&
                    status != PlannedStatus.done)
                  TextButton.icon(
                    key: ValueKey('wp_start_${item.id}'),
                    onPressed: () async {
                      Navigator.of(context).pop();
                      await startPlanned(context, ref, item);
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(l10n.wpStart),
                  ),
                if (editable) ...[
                  TextButton(
                    key: ValueKey('wp_move_${item.id}'),
                    onPressed: () => _move(context, actions),
                    child: Text(l10n.wpMove),
                  ),
                  TextButton(
                    key: ValueKey('wp_remove_${item.id}'),
                    onPressed: () => actions.remove(item.id),
                    child: Text(l10n.wpRemove),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _move(BuildContext context, PlannerActions actions) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showOptionSheet<CalendarDay>(
      context,
      title: l10n.wpMoveTitle,
      groups: [
        SheetOptionGroup([
          for (final other in week.days)
            if (!other.isBefore(week.today) && other != item.day)
              SheetOption(other, dayLong(l10n, other)),
        ]),
      ],
    );
    final to = picked?.firstOrNull;
    if (to != null) await actions.move(item.id, to);
  }
}

/// What the lifter can do with an activity of their own: start it as the
/// real session, say it is done or skipped (or take that back), change it.
/// While a coach manages the plan only starting it is left.
class _OwnActions extends ConsumerWidget {
  const _OwnActions({
    required this.item,
    required this.week,
    required this.status,
  });

  final PlannedSession item;
  final PlannedWeek week;
  final PlannedStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(plannerActionsProvider);
    final managed = watchPlanManager(ref) != null;
    final marked = item.isSkipped || (item.activity?.done ?? false);
    final open = status != PlannedStatus.done && !item.isSkipped;
    final markable = open && !item.isRest && !managed;
    final startable =
        open &&
        week.isCurrent &&
        !item.isRest &&
        canStart(item, week) &&
        (item.cardio != null || item.kind == PlannedKind.strength);
    return Wrap(
      spacing: 4,
      children: [
        if (startable)
          TextButton.icon(
            key: ValueKey('wp_start_${item.id}'),
            onPressed: () async {
              Navigator.of(context).pop();
              await startPlanned(context, ref, item);
            },
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(l10n.wpStart),
          ),
        if (markable && !item.day.isAfter(week.today))
          TextButton(
            key: ValueKey('wp_done_${item.id}'),
            onPressed: () => actions.markActivity(item, done: true),
            child: Text(l10n.paDone),
          ),
        if (markable)
          TextButton(
            key: ValueKey('wp_skip_${item.id}'),
            onPressed: () => actions.markActivity(item, skipped: true),
            child: Text(l10n.paSkip),
          ),
        if (marked && !managed)
          TextButton(
            key: ValueKey('wp_not_yet_${item.id}'),
            onPressed: () => actions.markActivity(item),
            child: Text(l10n.paNotYet),
          ),
        if (!item.day.isBefore(week.today) && !managed)
          TextButton(
            key: ValueKey('wp_edit_${item.id}'),
            onPressed: () => showActivitySheet(context, existing: item),
            child: Text(l10n.paEdit),
          ),
      ],
    );
  }
}
