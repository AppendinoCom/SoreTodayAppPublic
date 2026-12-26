import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/prefs_provider.dart';
import '../../domain/settings/app_prefs.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/glass/glass.dart';
import 'floating_tab_bar.dart';
import 'scroll_to_top.dart';
import 'shell_modals.dart';
import 'workout_in_progress_bar.dart';

/// The branch of Today; every branch is the index of its [AppTab].
const todayBranch = 0;

/// The branches the tab bar shows ([visibleTabs]): Today, Workouts,
/// Progress, Wellness while it is on, and Profile; in Wellness focus
/// Today, Wellness and Profile (docs/APP_FOCUS.md 1.1).
List<int> visibleBranches(AppFocus focus, {required bool wellness}) => [
  for (final tab in visibleTabs(focus: focus, wellnessEnabled: wellness))
    tab.index,
];

/// The frame around the tabs: the page, and the tab bar floating over its
/// bottom edge. Every tab keeps its own navigation stack.
class HomeShell extends ConsumerWidget {
  const HomeShell({
    required this.navigationShell,
    required this.modals,
    this.onTodayPage = false,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  /// The sheets open in the tabs, which the floating bars give way to.
  final ShellModals modals;

  /// Today's own page is in front, not a page pushed over it: its card may
  /// show the workout in progress, and the floating bar then gives way.
  final bool onTodayPage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final branches = visibleBranches(
      prefs.focus,
      wellness: prefs.wellness.enabled,
    );
    _landOnVisibleTab(branches);
    final onFirstTab = navigationShell.currentIndex == todayBranch;
    // Android's back: from another tab it goes to Today first, and only
    // leaves the app from there.
    return PopScope(
      canPop: onFirstTab,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTab(context, todayBranch);
      },
      child: _frame(context, l10n, branches),
    );
  }

  /// A tab that just disappeared (the focus or the Wellness switch changed,
  /// here or synced from another device) gives way to Today ([landingTab]).
  void _landOnVisibleTab(List<int> branches) {
    final current = AppTab.values[navigationShell.currentIndex];
    final landing = landingTab(current, [
      for (final branch in branches) AppTab.values[branch],
    ]);
    if (landing == current) return;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => navigationShell.goBranch(landing.index),
    );
  }

  /// The page, and the bars floating over it. Where the system keeps a
  /// strip at the side of the window ([SideRail]) the tabs stand at its
  /// lower end, elsewhere they float over the bottom edge. The page is the
  /// same child either way, so opening the phone keeps what it shows.
  Widget _frame(
    BuildContext context,
    AppLocalizations l10n,
    List<int> branches,
  ) {
    final rail = SideRail.of(context);
    final inProgress = WorkoutInProgressBar(
      onToday: onTodayPage && navigationShell.currentIndex == todayBranch,
      isLowest: rail != null,
    );
    return Stack(
      children: [
        Scaffold(
          // The content runs on beneath the floating bars, but not behind
          // the keyboard: a focused field must stay in sight.
          extendBody: MediaQuery.viewInsetsOf(context).bottom == 0,
          body: RailTabsRoom(
            height: rail == null
                ? 0
                : RailTabBar.heightFor(branches.length) + _aboveTabs,
            child: navigationShell,
          ),
          bottomNavigationBar: _GivesWay(
            modals: modals,
            child: rail != null
                ? BesideRail(child: inProgress)
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [inProgress, _tabs(context, l10n, branches)],
                  ),
          ),
        ),
        if (rail != null)
          Positioned(
            left: rail.isLeft ? rail.edgeGap(RailTabBar.width) : null,
            right: rail.isLeft ? null : rail.edgeGap(RailTabBar.width),
            bottom: math.max(rail.bottom, FloatingTabBar.minBottomGap),
            child: _GivesWay(
              modals: modals,
              child: _tabs(context, l10n, branches, isOnRail: true),
            ),
          ),
      ],
    );
  }

  /// The least room between a page's buttons on the rail and the tabs.
  static const _aboveTabs = 12.0;

  /// Every tab opens at the top of its page, never where it was left.
  void _goTab(BuildContext context, int branch, {bool initial = false}) {
    scrollToTop(context);
    navigationShell.goBranch(branch, initialLocation: initial);
  }

  Widget _tabs(
    BuildContext context,
    AppLocalizations l10n,
    List<int> branches, {
    bool isOnRail = false,
  }) {
    final current = navigationShell.currentIndex;
    // Today until a tab that just disappeared has given way to it.
    final selected = branches.contains(current) ? branches.indexOf(current) : 0;
    final tabs = [
      for (final branch in branches) _tab(l10n, AppTab.values[branch]),
    ];
    // Tapping the tab one is on goes back to its first page.
    void pick(int index) =>
        _goTab(context, branches[index], initial: branches[index] == current);
    return !isOnRail
        ? FloatingTabBar(selectedIndex: selected, onSelected: pick, tabs: tabs)
        : RailTabBar(selectedIndex: selected, onSelected: pick, tabs: tabs);
  }

  static FloatingTab _tab(AppLocalizations l10n, AppTab tab) => switch (tab) {
    AppTab.today => FloatingTab(
      icon: Icons.today_outlined,
      selectedIcon: Icons.today_rounded,
      label: l10n.tabToday,
    ),
    AppTab.workouts => FloatingTab(
      icon: Icons.event_note_outlined,
      selectedIcon: Icons.event_note_rounded,
      label: l10n.tabWorkouts,
    ),
    AppTab.progress => FloatingTab(
      icon: Icons.insights_rounded,
      label: l10n.tabProgress,
    ),
    AppTab.wellness => FloatingTab(
      icon: Icons.speed_rounded,
      label: l10n.tabWellness,
    ),
    AppTab.profile => FloatingTab(
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      label: l10n.tabProfile,
    ),
  };
}

/// A floating bar that gives way to the sheets open in the tabs. Hidden,
/// it keeps its room so nothing under it moves.
class _GivesWay extends StatelessWidget {
  const _GivesWay({required this.modals, required this.child});

  final ShellModals modals;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: modals,
    builder: (context, open, bars) => IgnorePointer(
      ignoring: open > 0,
      child: AnimatedOpacity(
        opacity: open > 0 ? 0 : 1,
        duration: const Duration(milliseconds: 150),
        child: ExcludeSemantics(excluding: open > 0, child: bars),
      ),
    ),
    child: child,
  );
}
