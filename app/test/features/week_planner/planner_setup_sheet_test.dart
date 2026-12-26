import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/week_planner/planner_input.dart';
import 'package:soretoday/features/week_planner/planner_providers.dart';
import 'package:soretoday/features/week_planner/planner_setup_sheet.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

import '../../support/choices.dart';

class _Saved extends PlannerActions {
  _Saved(super.ref);

  TrainingProfile? profile;
  PlannerSettings? settings;

  @override
  Future<void> saveProfile(TrainingProfile profile) async =>
      this.profile = profile;

  @override
  Future<void> saveSettings(PlannerSettings settings) async =>
      this.settings = settings;
}

void main() {
  _Saved? saved;
  setUp(() => saved = null);

  Future<void> open(
    WidgetTester tester, {
    required bool hasProfile,
    PlannerSettings settings = const PlannerSettings(),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(1125, 2436);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          plannerActionsProvider.overrideWith((ref) => saved = _Saved(ref)),
        ],
        child: MaterialApp(
          theme: appTheme(Brightness.light),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: textScale,
            maxScaleFactor: textScale,
            child: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showPlannerSetup(
                    context,
                    PlannerSetup(
                      profile: const TrainingProfile(daysPerWeek: 4),
                      hasProfile: hasProfile,
                      settings: settings,
                      hasSettings: true,
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('goal, days and rest day are saved as picked', (tester) async {
    await open(tester, hasProfile: false);
    expect(
      find.bySemanticsLabel('What do you train for?, Build muscle'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('wp_goal')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get stronger'));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('What do you train for?, Get stronger'),
      findsOneWidget,
    );
    await stepTo(tester, 'wp_days', '5');
    await tester.ensureVisible(find.byKey(const ValueKey('wp_rest')));
    await tester.tap(find.byKey(const ValueKey('wp_rest')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('wp_setup_done')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('wp_setup_done')));
    await tester.pumpAndSettle();
    expect(saved?.profile?.goal, TrainingGoal.getStronger);
    expect(saved?.profile?.daysPerWeek, 5);
    expect(saved?.settings?.minRestDays, 0);
  });

  testWidgets('a known profile is not asked again; cardio is not asked here', (
    tester,
  ) async {
    await open(tester, hasProfile: true);
    expect(find.byKey(const ValueKey('wp_goal')), findsNothing);
    expect(find.byKey(const ValueKey('wp_days')), findsNothing);
    expect(find.byKey(const ValueKey('wp_cardio')), findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('wp_setup_done')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('wp_setup_done')));
    await tester.pumpAndSettle();
    expect(saved?.profile, isNull);
    expect(saved?.settings?.minRestDays, 1);
  });

  testWidgets('Cancel saves nothing', (tester) async {
    await open(tester, hasProfile: false);
    await tester.tap(find.byKey(const ValueKey('wp_setup_cancel')));
    await tester.pumpAndSettle();
    expect(saved?.settings, isNull);
  });

  testWidgets('works at the largest text', (tester) async {
    await open(tester, hasProfile: false, textScale: 3.1);
    expect(tester.takeException(), isNull);
  });
}
