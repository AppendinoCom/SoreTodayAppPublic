import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/domain/analysis/plan_analysis.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/week_plan/week_plan.dart';
import 'package:soretoday/features/program/analysis/analysis_screen.dart';
import 'package:soretoday/features/program/program.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

import '../support/analysis_builders.dart';

const _sixty = AnalysisSettings(sessionMinutes: 60);

/// [home] on an iPhone 13 mini sized screen, with the test catalogue and
/// [settings]; [planAnalysisRoute] leads to the full check.
Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  AnalysisSettings settings = _sixty,
  bool scrolls = true,
}) async {
  tester.view.physicalSize = const Size(1125, 2436);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => scrolls
            ? Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: home,
                ),
              )
            : home,
      ),
      GoRoute(
        path: planAnalysisRoute,
        builder: (context, state) =>
            PlanAnalysisScreen(subject: state.extra! as AnalysisSubject),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        exerciseCatalogueProvider.overrideWith(
          (ref) async => analysisExercises,
        ),
        analysisSettingsProvider.overrideWithValue(settings),
      ],
      child: MaterialApp.router(
        theme: appTheme(Brightness.light),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The full check of [subject], opened from its card.
Future<void> _open(
  WidgetTester tester,
  AnalysisSubject subject, {
  AnalysisSettings settings = _sixty,
}) async {
  await _pump(tester, AnalysisCard(subject: subject), settings: settings);
  await tester.tap(find.byKey(const Key('analysis_card')));
  await tester.pumpAndSettle();
  expect(find.byType(PlanAnalysisScreen), findsOneWidget);
}

WeekPlanSubject get _balancedWeek =>
    WeekPlanSubject(balancedWeekPlan, routinesById(balancedDays(rir: 2)));

WeekPlanSubject get _faultyWeek => WeekPlanSubject(
  const WeekPlan({1: 'chest1', 2: 'chest2'}),
  routinesById(faultyDays()),
);

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.dragUntilVisible(
    finder,
    find.byKey(const Key('analysis_list')),
    const Offset(0, -200),
  );
  // Into the middle of the screen, clear of the bars.
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pumpAndSettle();
}

void main() {
  group('card', () {
    testWidgets('an empty plan leaves the card out, or says so in an editor', (
      tester,
    ) async {
      const empty = Routine(id: 'r', name: 'Empty', slots: []);
      await _pump(tester, const AnalysisCard(subject: RoutineSubject(empty)));
      expect(find.byKey(const Key('analysis_card')), findsNothing);

      await _pump(
        tester,
        const AnalysisCard(subject: RoutineSubject(empty), showsEmpty: true),
      );
      expect(find.byKey(const Key('analysis_card')), findsOneWidget);
      expect(
        find.text('Add exercises to see how this plan measures up.'),
        findsOneWidget,
      );
    });

    testWidgets('a balanced week is on target in every check', (tester) async {
      await _pump(tester, AnalysisCard(subject: _balancedWeek));
      expect(find.text('PLAN CHECK'), findsOneWidget);
      expect(find.text('10 on target'), findsOneWidget);
      expect(find.text('Every check is on target.'), findsOneWidget);
      expect(
        find.text('Checked for Build muscle · intermediate'),
        findsOneWidget,
      );
    });

    testWidgets('a plan with clear faults leads with the worst one', (
      tester,
    ) async {
      await _pump(tester, AnalysisCard(subject: _faultyWeek));
      expect(find.textContaining('holding you back'), findsOneWidget);
      expect(find.text('Chest: 40 sets a week'), findsOneWidget);
      expect(
        find.text('Take out about 20 sets for Chest a week.'),
        findsOneWidget,
      );
    });
  });

  group('screen', () {
    testWidgets('a balanced week shows its bars, grid, figure and checks', (
      tester,
    ) async {
      await _open(tester, _balancedWeek);
      expect(find.byKey(const Key('analysis_findings')), findsNothing);
      expect(find.byKey(const Key('analysis_on_target')), findsOneWidget);
      await _scrollTo(tester, find.byKey(const Key('analysis_volume_Chest')));
      expect(find.text('Weekly sets per muscle'), findsOneWidget);
      await _scrollTo(tester, find.text('Muscles by day'));
      expect(find.text('Mon'), findsOneWidget);
      await _scrollTo(tester, find.byKey(const Key('analysis_figure_front')));
      await _scrollTo(tester, find.text('Push'));
      expect(find.text('Guideline: pull at 0.8–1.5 times push'), findsOne);
      await _scrollTo(tester, find.byKey(const Key('analysis_rep_bar')));
      // Each share of the rep mix fills the bar's height, not none of it.
      final shares = find.descendant(
        of: find.byKey(const Key('analysis_rep_bar')),
        matching: find.byType(ColoredBox),
      );
      expect(shares, findsWidgets);
      expect(tester.getSize(shares.first).height, 12);
      await _scrollTo(tester, find.text('Session time'));
    });

    testWidgets('faults come with a reason and a fix, and a bar drills down', (
      tester,
    ) async {
      await _open(tester, _faultyWeek);
      final findings = find.byKey(const Key('analysis_findings'));
      expect(findings, findsOneWidget);
      expect(
        find.descendant(of: findings, matching: find.text('No squat')),
        findsOneWidget,
      );
      expect(find.text('Add a squat, leg press or lunge.'), findsOneWidget);
      expect(
        find.text(
          'Put a rest day between Chest 1 and Chest 2, or move the '
          'Chest work off one of them.',
        ),
        findsOneWidget,
      );
      await _scrollTo(tester, find.byKey(const Key('analysis_volume_Chest')));
      await tester.tap(find.byKey(const Key('analysis_volume_Chest')));
      await tester.pumpAndSettle();
      final drill = find.byKey(const Key('analysis_drill'));
      expect(drill, findsOneWidget);
      expect(
        find.descendant(of: drill, matching: find.text('Barbell Bench Press')),
        findsNWidgets(2),
      );
      expect(
        find.descendant(of: drill, matching: find.text('Chest 1')),
        findsWidgets,
      );
      await tester.tapAt(const Offset(20, 40));
      await tester.pumpAndSettle();
      await _scrollTo(tester, find.byKey(const Key('analysis_not_classified')));
      expect(find.textContaining('Zercher Carry Thing'), findsOneWidget);
    });

    testWidgets('a strength goal grades the main lifts first', (tester) async {
      final days = balancedDays(rir: 2);
      await _open(
        tester,
        WeekPlanSubject(balancedWeekPlan, routinesById(days)),
        settings: const AnalysisSettings(goal: TrainingGoal.getStronger),
      );
      expect(
        find.text('Checked for Get stronger · intermediate'),
        findsOneWidget,
      );
      final findings = find.byKey(const Key('analysis_findings'));
      expect(
        find.descendant(
          of: findings,
          matching: find.text('Overhead press: 3 sets on 1 day a week'),
        ),
        findsOneWidget,
      );
      expect(
        find.text('Build Overhead Press up to about 4 sets a week.'),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: findings,
          matching: find.text('No heavy sets on the big lifts'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a program shows its weeks, the deload lower, and picks one', (
      tester,
    ) async {
      await _open(
        tester,
        ProgramSubject(balancedProgram(weeks: 6, deloadWeek: 6)),
      );
      expect(find.text('Weeks'), findsOneWidget);
      for (var week = 1; week <= 6; week++) {
        expect(find.byKey(Key('analysis_week_$week')), findsOneWidget);
      }
      await tester.tap(find.byKey(const Key('analysis_week_6')));
      await tester.pumpAndSettle();
      await _scrollTo(tester, find.byKey(const Key('analysis_volume_Chest')));
      expect(find.text('Week 6'), findsWidgets);
      expect(find.text('Week 1'), findsNothing);
    });

    testWidgets('one routine says weekly checks need a week', (tester) async {
      await _open(tester, RoutineSubject(balancedDays().first));
      expect(find.byKey(const Key('analysis_session_note')), findsOneWidget);
      await _scrollTo(tester, find.text('Session time'));
      expect(find.text('Sets per muscle'), findsWidgets);
      expect(find.text('Muscles by day'), findsNothing);
      expect(find.text('Balance'), findsNothing);
    });

    testWidgets('an empty plan says what to add', (tester) async {
      await _pump(
        tester,
        const PlanAnalysisScreen(
          subject: RoutineSubject(Routine(id: 'r', name: 'E', slots: [])),
        ),
        scrolls: false,
      );
      expect(
        find.text('Add exercises to see how this plan measures up.'),
        findsOneWidget,
      );
    });
  });
}
