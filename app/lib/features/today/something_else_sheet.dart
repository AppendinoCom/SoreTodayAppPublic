import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/routine_providers.dart';
import '../../data/routine_repository.dart';
import '../../domain/run/week_leftover.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/option_sheet.dart';
import '../program/program.dart';
import 'today_text.dart';

/// What the "Do something else" sheet offers instead of today's plan.
enum OtherChoice { smart, routine, otherDay, cardio, empty, skip }

/// Offers something else to train than [plannedName] (`null` on a rest
/// day): the Smart workout, a routine, another day of the program's week,
/// cardio, an empty workout or, for a program day ([skippable]), skipping
/// it. The planned day stays planned unless skipped.
Future<void> showSomethingElse(
  BuildContext context,
  WidgetRef ref, {
  String? plannedName,
  bool skippable = false,
}) async {
  final choice = await showModalBottomSheet<OtherChoice>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) =>
        _SomethingElseSheet(plannedName: plannedName, skippable: skippable),
  );
  if (choice == null || !context.mounted) return;
  final run = ref.read(runStateProvider).value;
  switch (choice) {
    case OtherChoice.smart:
      await context.push(generateRoute);
    case OtherChoice.routine:
      final routines = ref.read(routinesProvider).value ?? const [];
      if (routines.isEmpty) {
        showPlans(context, ref, PlansSegment.routines);
      } else {
        await startOtherWorkout(context, ref);
      }
    case OtherChoice.otherDay:
      if (run != null) await pickAnotherDay(context, run);
    case OtherChoice.cardio:
      await context.push(cardioRoute);
    case OtherChoice.empty:
      await startFreeWorkout(context, ref);
    case OtherChoice.skip:
      if (run != null) await skipUpNext(context, ref, run);
  }
}

class _SomethingElseSheet extends ConsumerWidget {
  const _SomethingElseSheet({
    required this.plannedName,
    required this.skippable,
  });

  final String? plannedName;
  final bool skippable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final run = ref.watch(runStateProvider).value;
    final follows = run != null && !run.run.isPaused;
    final otherDays = follows ? _otherDaysOf(l10n, run) : const <String>[];
    final next = follows ? run.progress.next : null;
    final canSkip = skippable && next != null;
    final name = plannedName;
    void pick(OtherChoice choice) => Navigator.of(context).pop(choice);
    return SingleChildScrollView(
      key: const ValueKey('today_something_else_sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: Text(
              name == null ? l10n.thInsteadOfRest : l10n.thInsteadOf(name),
              style: AppText.section.copyWith(color: c.tx),
            ),
          ),
          SurfaceCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                _Option(
                  choice: OtherChoice.smart,
                  icon: Icons.auto_awesome_rounded,
                  title: l10n.thOptSmart,
                  body: l10n.thOptSmartBody,
                  onTap: pick,
                ),
                _Option(
                  choice: OtherChoice.routine,
                  icon: Icons.article_outlined,
                  title: l10n.thOptRoutine,
                  body: _routinesText(l10n, ref),
                  onTap: pick,
                ),
                if (otherDays.isNotEmpty)
                  _Option(
                    choice: OtherChoice.otherDay,
                    icon: Icons.event_available_rounded,
                    title: l10n.thOptOtherDay,
                    body: otherDays.join(' · '),
                    onTap: pick,
                  ),
                _Option(
                  choice: OtherChoice.cardio,
                  icon: Icons.directions_run_rounded,
                  title: l10n.thOptCardio,
                  body: l10n.thOptCardioBody,
                  onTap: pick,
                  color: c.bl,
                  tint: c.bll,
                ),
                _Option(
                  choice: OtherChoice.empty,
                  icon: Icons.add_rounded,
                  title: l10n.thOptEmpty,
                  body: l10n.thOptEmptyBody,
                  onTap: pick,
                  color: c.mu,
                  tint: c.seg,
                ),
                if (canSkip && name != null)
                  _Option(
                    choice: OtherChoice.skip,
                    icon: Icons.close_rounded,
                    title: l10n.thOptSkip,
                    body: nextText(
                      l10n,
                      run!.progress,
                      nextAfterSkipping(run.progress, [next], DateTime.now()),
                    ),
                    onTap: pick,
                    color: c.mu,
                    tint: c.seg,
                  ),
              ],
            ),
          ),
          if (name != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
              child: Text(
                l10n.thStaysPlanned(name),
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            ),
        ],
      ),
    );
  }

  /// "Push A, Pull A, Legs A and 6 more", or how to get a first routine.
  String _routinesText(AppLocalizations l10n, WidgetRef ref) {
    final names = [
      for (final entry
          in ref.watch(routinesProvider).value ?? const <StoredRoutine>[])
        if (!entry.routine.isRest) l10n.routineName(entry.routine.name),
    ];
    if (names.isEmpty) return l10n.thOptRoutineNone;
    if (names.length <= 3) return names.join(', ');
    return l10n.thAndMore(names.take(3).join(', '), names.length - 3);
  }
}

/// The other days of the program's current week: "Day 3 · Lower".
List<String> _otherDaysOf(AppLocalizations l10n, RunState run) {
  final progress = run.progress;
  final week = progress.currentWeek;
  final next = progress.next;
  return [
    for (final (index, day)
        in progress.trainingDays.where((d) => d.weekNumber == week).indexed)
      if (day.dayId != next?.dayId)
        spotTitle(
          l10n,
          day: index + 1,
          name: progress.plan(week, day.dayId).name,
        ),
  ];
}

class _Option extends StatelessWidget {
  const _Option({
    required this.choice,
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
    this.color,
    this.tint,
  });

  final OtherChoice choice;
  final IconData icon;
  final String title;
  final String body;
  final void Function(OtherChoice) onTap;
  final Color? color;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ListTile(
      key: ValueKey('today_other_${choice.name}'),
      leading: IconTile(icon, color: color, tint: tint),
      title: Text(title, style: AppText.cardTitle.copyWith(color: c.tx)),
      subtitle: Text(body, style: AppText.secondary.copyWith(color: c.mu)),
      trailing: Icon(Icons.chevron_right_rounded, color: c.li),
      onTap: () => onTap(choice),
    );
  }
}

/// A sheet with the days of the current week, to train another one than
/// the day up next; the chosen day's plan opens, with its own Start.
Future<void> pickAnotherDay(BuildContext context, RunState state) async {
  final l10n = AppLocalizations.of(context);
  final progress = state.progress;
  final week = progress.currentWeek;
  final days = progress.trainingDays.where((day) => day.weekNumber == week);
  final chosen = await showOptionSheet<String>(
    context,
    title: l10n.todayPickDayTitle(planUnitOf(state.run.program), week),
    selected: {?progress.next?.dayId},
    groups: [
      SheetOptionGroup([
        for (final day in days)
          SheetOption(
            day.dayId,
            l10n.todayPickDayOption(
              progress.plan(week, day.dayId).name,
              dayStatusLabel(l10n, progress.statusOf(week, day.dayId)),
            ),
          ),
      ]),
    ],
  );
  final dayId = chosen?.firstOrNull;
  if (dayId == null || !context.mounted) return;
  await context.push(programDayRoute(week, dayId));
}
