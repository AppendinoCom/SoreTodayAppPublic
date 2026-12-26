import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/account/plan_manager_providers.dart';
import '../../data/week_plan_providers.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/week_plan/week_plan.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/option_sheet.dart';
import '../program/program.dart';
import 'week_text.dart';

/// What can be done with one day of this week: train it, move its workout
/// to another day or another day's workout to it, put the week back, or
/// change the standing plan.
Future<void> showDaySheet(
  BuildContext context,
  WidgetRef ref,
  WeekState week,
  PlannedDay day,
) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  useSafeArea: true,
  isScrollControlled: true,
  builder: (sheetContext) =>
      _DaySheet(week: week, day: day, host: context, ref: ref),
);

/// Days of this week the workout of [day] could go to.
List<PlannedDay> moveTargets(WeekState week, PlannedDay day) => [
  for (final other in week.schedule)
    if (canMove(from: day.day, to: other.day, today: week.today) &&
        !week.isTrained(other.day))
      other,
];

/// Days of this week whose workout could come to [day].
List<PlannedDay> moveSources(WeekState week, PlannedDay day) => [
  for (final other in week.schedule)
    if (!other.isRest &&
        !week.isTrained(other.day) &&
        canMove(from: other.day, to: day.day, today: week.today))
      other,
];

class _DaySheet extends StatelessWidget {
  const _DaySheet({
    required this.week,
    required this.day,
    required this.host,
    required this.ref,
  });

  final WeekState week;
  final PlannedDay day;

  /// The screen the sheet was opened from and its ref, which outlive the
  /// sheet.
  final BuildContext host;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final routine = week.routineOf(day);
    final moved = movedLabel(l10n, day);
    final trained = week.isTrained(day.day);
    // A coach who manages the plan moves its days; the lifter trains them.
    final managed = ref.read(planManagerProvider).value != null;
    final date = DateFormat.MMMd(l10n.localeName).format(day.day.at(12, 0));
    void close() => Navigator.of(context).pop();
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${weekdayTitle(l10n, day.day.weekday)} · $date',
                    style: AppText.secondary.copyWith(color: c.mu),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dayWorkoutName(l10n, week, day),
                    style: AppText.detailTitle.copyWith(
                      color: c.tx,
                      fontSize: 22,
                    ),
                  ),
                  if (trained || moved != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      trained ? l10n.weekDone : moved!,
                      style: AppText.secondary.copyWith(
                        color: trained ? c.gr : c.am,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (routine != null && day.day == week.today && !trained)
              _Action(
                icon: Icons.play_arrow_rounded,
                label: l10n.weekStartRoutine(l10n.routineName(routine.name)),
                onTap: () {
                  close();
                  startFreeWorkout(host, ref, routine: routine);
                },
              ),
            if (!managed &&
                !day.isRest &&
                !trained &&
                moveTargets(week, day).isNotEmpty)
              _Action(
                icon: Icons.east_rounded,
                label: l10n.weekMove,
                onTap: () {
                  close();
                  _moveAway(host, ref, week, day);
                },
              ),
            if (!managed && day.isRest && moveSources(week, day).isNotEmpty)
              _Action(
                icon: Icons.west_rounded,
                label: l10n.weekMoveHere,
                onTap: () {
                  close();
                  _moveHere(host, ref, week, day);
                },
              ),
            if (!managed && week.hasMoves)
              _Action(
                icon: Icons.undo_rounded,
                label: l10n.weekUndoMoves,
                onTap: () {
                  close();
                  ref.read(weekPlanActionsProvider).undoMoves();
                },
              ),
            _Action(
              icon: Icons.edit_calendar_rounded,
              label: l10n.weekEdit,
              onTap: () {
                close();
                host.push(weekPlanRoute);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: Icon(icon, color: c.acd),
      title: Text(label, style: AppText.bodyLg.copyWith(color: c.tx)),
      onTap: onTap,
    );
  }
}

/// `Thursday · Pull`: a day and what it holds now.
String _dayOption(AppLocalizations l10n, WeekState week, PlannedDay day) =>
    '${weekdayTitle(l10n, day.day.weekday)} · '
    '${dayWorkoutName(l10n, week, day)}';

Future<void> _moveAway(
  BuildContext context,
  WidgetRef ref,
  WeekState week,
  PlannedDay day,
) async {
  final l10n = AppLocalizations.of(context);
  final chosen = await showOptionSheet<CalendarDay>(
    context,
    title: l10n.weekMoveTitle(dayWorkoutName(l10n, week, day)),
    groups: [
      SheetOptionGroup([
        for (final target in moveTargets(week, day))
          SheetOption(target.day, _dayOption(l10n, week, target)),
      ], title: l10n.weekMoveHint),
    ],
  );
  final to = chosen?.firstOrNull;
  if (to != null) await ref.read(weekPlanActionsProvider).move(day.day, to);
}

Future<void> _moveHere(
  BuildContext context,
  WidgetRef ref,
  WeekState week,
  PlannedDay day,
) async {
  final l10n = AppLocalizations.of(context);
  final chosen = await showOptionSheet<CalendarDay>(
    context,
    title: l10n.weekMoveHereTitle,
    groups: [
      SheetOptionGroup([
        for (final source in moveSources(week, day))
          SheetOption(source.day, _dayOption(l10n, week, source)),
      ], title: l10n.weekMoveHint),
    ],
  );
  final from = chosen?.firstOrNull;
  if (from != null) await ref.read(weekPlanActionsProvider).move(from, day.day);
}
