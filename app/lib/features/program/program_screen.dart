import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../l10n/generated/app_localizations.dart';
import '../coaching/coaching.dart';
import '../common/glass/glass.dart';
import '../common/layout/two_panes.dart';
import '../common/layout/window_shape.dart';
import '../common/tab_header.dart';
import 'day_plan_view.dart';
import 'library/day_pane.dart';
import 'library/plans_section.dart';
import 'library/program_section.dart';
import 'library/routines_section.dart';
import 'quick_start_row.dart';
import 'run_state.dart';

/// The Workouts tab, a library of what to train: three quick starts (an
/// empty workout, the Smart workout, cardio), then the program the lifter
/// follows, their routines, and the plans to start from. Each section
/// opens a page of its own; there is no switch between parts. The history
/// lives under Progress.
///
/// A wide window shows the program's day picked beside the library.
class ProgramScreen extends ConsumerStatefulWidget {
  const ProgramScreen({super.key});

  @override
  ConsumerState<ProgramScreen> createState() => _ProgramScreenState();
}

class _ProgramScreenState extends ConsumerState<ProgramScreen> {
  RunDay? _picked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shape = WindowShape.of(context);
    final hasRail = SideRail.of(context) != null;
    final search = IconButton(
      key: const ValueKey('wk_search'),
      tooltip: l10n.wkSearch,
      onPressed: () => context.push(workoutsSearchRoute),
      icon: const Icon(Icons.search_rounded),
    );
    // Search belongs to the library: beside a second pane it stays above
    // its own.
    final searchOnRail = hasRail && shape != WindowShape.wide;
    final header = TabHeader(
      title: l10n.tabWorkouts,
      actions: [if (!searchOnRail) search],
    );
    if (shape != WindowShape.wide) {
      return TabScaffold.collapsing(
        title: l10n.tabWorkouts,
        railButtons: [if (searchOnRail) search],
        body: _Library(
          header: header,
          sections: shape == WindowShape.tall
              ? const [
                  SideBySide(start: ProgramSection(), end: RoutinesSection()),
                  PlansSection(),
                ]
              : const [ProgramSection(), RoutinesSection(), PlansSection()],
        ),
      );
    }
    final run = ref.watch(runStateProvider).value;
    final day = run == null ? null : paneDayOf(run, _picked);
    final edit = day == null || watchPlanManager(ref) != null
        ? null
        : EditDayButton(
            programId: run!.run.program.id,
            weekNumber: day.week,
            dayId: day.dayId,
          );
    return TabScaffold.collapsing(
      title: l10n.tabWorkouts,
      railButtons: [?edit],
      body: TwoPanes(
        left: day == null
            ? _Library(
                header: header,
                sections: const [ProgramSection()],
                isPane: true,
              )
            : DayPaneScope(
                shown: day,
                onPick: (day) => setState(() => _picked = day),
                child: _Library(
                  header: header,
                  sections: const [
                    ProgramSection(),
                    RoutinesSection(),
                    PlansSection(),
                  ],
                  isPane: true,
                ),
              ),
        right: day == null
            ? const _Library(
                sections: [RoutinesSection(), PlansSection()],
                isPane: true,
              )
            : DayPane(day: day, trailing: hasRail ? null : edit),
      ),
    );
  }
}

/// The quick starts under [header], then [sections]; without a header the
/// sections alone.
class _Library extends StatelessWidget {
  const _Library({required this.sections, this.header, this.isPane = false});

  final Widget? header;
  final List<Widget> sections;

  /// One of two panes, not the whole page.
  final bool isPane;

  @override
  Widget build(BuildContext context) {
    final bars = MediaQuery.paddingOf(context);
    final header = this.header;
    return CustomScrollView(
      key: header == null ? null : const ValueKey('workouts_library'),
      primary: isPane ? false : null,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.only(top: bars.top),
          sliver: SliverToBoxAdapter(child: header),
        ),
        if (header != null)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: 4),
              child: QuickStartRow(),
            ),
          ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            isPane && header == null ? TwoPanes.inner : 16,
            0,
            isPane ? TwoPanes.inner : 16,
            28,
          ).underBottomBar(context),
          sliver: SliverList(delegate: SliverChildListDelegate(sections)),
        ),
      ],
    );
  }
}
