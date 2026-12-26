import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/layout/two_panes.dart';
import '../day_detail_state.dart';
import '../day_plan_view.dart';
import '../plan_text.dart';
import '../run_state.dart';
import '../run_widgets.dart';

/// A day of the run: its week and its id.
typedef RunDay = ({int week, String dayId});

/// The day the pane beside the library shows: the one [picked] while the
/// run is in its week, else the day up next, else the week's first. `null`
/// when the cycle is done.
RunDay? paneDayOf(RunState state, RunDay? picked) {
  final progress = state.progress;
  if (progress.isCycleDone) return null;
  final week = progress.currentWeek;
  final days = [
    for (final day in state.run.program.days)
      if (!progress.plan(week, day.id).isRest) day.id,
  ];
  if (days.isEmpty) return null;
  if (picked != null && picked.week == week && days.contains(picked.dayId)) {
    return picked;
  }
  final next = progress.next;
  final isNextHere = next?.weekNumber == week && days.contains(next?.dayId);
  return (week: week, dayId: isNextHere ? next!.dayId : days.first);
}

/// Tells the library's list of days that a pane beside it shows the day
/// picked; without it a day opens as a page of its own.
class DayPaneScope extends InheritedWidget {
  const DayPaneScope({
    required this.shown,
    required this.onPick,
    required super.child,
    super.key,
  });

  final RunDay shown;
  final ValueChanged<RunDay> onPick;

  static DayPaneScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DayPaneScope>();

  @override
  bool updateShouldNotify(DayPaneScope oldWidget) => oldWidget.shown != shown;
}

/// The day picked in the library, whole, with its main action under it.
class DayPane extends ConsumerWidget {
  const DayPane({required this.day, this.trailing, super.key});

  final RunDay day;

  /// A button at the top of the pane, where no side rail holds it.
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = dayDetailProvider((day.week, day.dayId));
    final detail = ref.watch(provider);
    return detail.when(
      skipLoadingOnReload: true,
      data: (detail) {
        if (detail == null) {
          return Center(child: Text(l10n.dayNotFound, style: AppText.bodyLg));
        }
        final program = detail.state.run.program;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                children: [
                  MediaQuery.removePadding(
                    context: context,
                    removeBottom: true,
                    child: DayPlanBody(
                      key: ValueKey(day),
                      detail: detail,
                      eyebrow: [
                        if (program.weeks.isNotEmpty)
                          l10n.planWeek(planUnitOf(program), day.week),
                        l10n.plan(program.name),
                      ].join(' · '),
                      padding: const EdgeInsets.fromLTRB(
                        TwoPanes.inner,
                        6,
                        TwoPanes.inner,
                        12,
                      ),
                    ),
                  ),
                  if (trailing case final button?)
                    Positioned(
                      top: MediaQuery.paddingOf(context).top,
                      right: 4,
                      child: button,
                    ),
                ],
              ),
            ),
            DayActionBar(detail: detail, isBar: false),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) =>
          LoadFailed(onRetry: () => ref.invalidate(provider)),
    );
  }
}
