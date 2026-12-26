import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../domain/settings/app_focus.dart';
import '../../hosting/hosting.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../coaching/day_note_card.dart';
import '../common/glass/glass.dart';
import '../common/layout/two_panes.dart';
import '../common/layout/window_shape.dart';
import '../common/tab_header.dart';
import '../gyms/gym_chip.dart';
import '../onboarding/onboarding.dart';
import '../program/program.dart';
import '../week_planner/week_planner.dart';
import '../wellness/wellness.dart';
import 'getting_started_card.dart';
import 'today_below_hero.dart';
import 'today_context_cards.dart';
import 'today_hero_provider.dart';
import 'today_hero_view.dart';
import 'today_plan_check.dart';
import 'week_strip_card.dart';
import 'wellness_today_body.dart';
import '../common/notice/notice.dart';

/// The home screen: one card chosen by where today stands, with at most
/// one main action, a quiet way to do something else under it, then this
/// week, at most one card that needs the lifter now, and last the plan
/// in use checked against the lifter's goal.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A program day the lifter made lighter is made so when it starts.
    ref.watch(lighterDayApplierProvider);
    ref.listen(importControllerProvider, (previous, next) {
      final message = _importMessage(AppLocalizations.of(context), next);
      if (message == null) return;
      Notices.of(context).show(message);
    });
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    // Wellness focus has its own Today (docs/APP_FOCUS.md part 3); the
    // workout Today below is untouched by it.
    final wellnessFocus =
        ref.watch(prefsProvider).value?.focus == AppFocus.wellness;
    final date = DateFormat.MMMMEEEEd(l10n.localeName).format(now.toLocal());
    return OnboardingGate(
      child: TabScaffold.collapsing(
        title: l10n.tabToday,
        body: _TodayPage(
          isWellness: wellnessFocus,
          header: TabHeader(
            title: l10n.tabToday,
            overline: toBeginningOfSentenceCase(date),
            actions: wellnessFocus
                ? const []
                : const [GymChip(), SizedBox(width: 8)],
          ),
        ),
      ),
    );
  }

  String? _importMessage(AppLocalizations l10n, ImportState state) {
    if (state.phase != ImportPhase.done) return null;
    final summary = state.summary;
    if (summary != null) {
      return l10n.importDone(
        l10n.plan(summary.programName),
        summary.workoutCount,
        summary.setCount,
        summary.noteCount,
      );
    }
    final added = state.addedProgram;
    return added == null ? null : l10n.programAdded(added);
  }
}

/// Today laid out for the window: one column; the week and the plan check
/// beside each other under the card on a tall one; or two panes, what to
/// do now on the left and where the week stands on the right.
class _TodayPage extends ConsumerWidget {
  const _TodayPage({required this.header, required this.isWellness});

  final Widget header;

  /// Wellness focus has a Today of its own, in one column.
  final bool isWellness;

  static const _side = 16.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shape = isWellness ? WindowShape.narrow : WindowShape.of(context);
    final padding = const EdgeInsets.only(bottom: 28).underBars(context);
    if (shape != WindowShape.wide) {
      return ListView(
        key: const ValueKey('today_list'),
        padding: padding,
        children: [
          header,
          Padding(
            padding: const EdgeInsets.fromLTRB(_side, 4, _side, 0),
            child: isWellness
                ? const WellnessTodayBody()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _TodayNow(),
                      const SizedBox(height: 16),
                      _TodayWeek(isPaired: shape == WindowShape.tall),
                    ],
                  ),
          ),
        ],
      );
    }
    return TwoPanes(
      left: ListView(
        key: const ValueKey('today_list'),
        primary: false,
        padding: padding,
        children: [
          header,
          const Padding(
            padding: EdgeInsets.fromLTRB(_side, 4, TwoPanes.inner, 0),
            child: _TodayNow(),
          ),
        ],
      ),
      right: ListView(
        key: const ValueKey('today_week_pane'),
        primary: false,
        padding: padding.copyWith(top: padding.top + 6),
        children: const [
          Padding(
            padding: EdgeInsets.fromLTRB(TwoPanes.inner, 0, TwoPanes.inner, 0),
            child: _TodayWeek(),
          ),
        ],
      ),
    );
  }
}

/// What to do now: anything that needs the lifter first, then the card.
class _TodayNow extends ConsumerWidget {
  const _TodayNow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hero = ref.watch(todayHeroProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TodayDayNotes(),
        const NewWellnessCard(),
        const TodayReadinessCard(),
        const TodayCheckInCard(),
        if (hero is! HeroFirstRun) const SorenessCard(),
        const LeftoverCard(),
        TodayHeroView(state: hero),
        if (hero != null) ...[
          TodayBelowHero(state: hero),
          ref.watch(hostedPartProvider).todayCard(hero),
        ],
      ],
    );
  }
}

/// Where the week stands, one card that may need the lifter, and the plan
/// checked. [isPaired] puts the plan check beside the other two.
class _TodayWeek extends ConsumerWidget {
  const _TodayWeek({this.isPaired = false});

  final bool isPaired;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFirstRun = ref.watch(todayHeroProvider) is HeroFirstRun;
    final week = [
      if (isFirstRun) const GettingStartedCard() else const WeekStripCard(),
      const TodayContextCard(),
    ];
    final hasCheck =
        !isFirstRun && TodayPlanCheck.planCheckSubjectOf(ref) != null;
    if (isPaired && hasCheck) {
      return SideBySide(
        start: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: week,
        ),
        end: const TodayPlanCheck(isFirst: true),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [...week, if (!isFirstRun) const TodayPlanCheck()],
    );
  }
}
