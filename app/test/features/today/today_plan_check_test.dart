import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/week_plan_repository.dart';
import 'package:soretoday/domain/onboarding/onboarding_profile.dart';
import 'package:soretoday/domain/week_plan/week_plan.dart';

import '../../support/app_harness.dart';
import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await SettingsRepository(db).put(OnboardingProfile.keyCompleted, true);
  });
  tearDown(() => db.close());

  testWidgets('a program in use: Today ends with its plan check, and a tap '
      'opens the whole check', (tester) async {
    await seedFixture(db);
    await pumpApp(tester, db);
    await reveal(tester, _key('today_plan_check'));
    expect(_key('analysis_card'), findsOneWidget);

    await tapOn(tester, _key('analysis_card'));
    expect(_key('analysis_header'), findsOneWidget);
  });

  testWidgets('no program: Today checks the standing week', (tester) async {
    await seedTraining(db);
    await saveRoutine(db, upperRoutine);
    await WeekPlanRepository(db).savePlan(const WeekPlan({6: 'r.upper'}));
    await pumpTrainingApp(tester, db);
    await reveal(tester, _key('today_plan_check'));
    expect(_key('analysis_card'), findsOneWidget);
  });

  testWidgets('no program and no week plan: no plan check', (tester) async {
    await seedTraining(db);
    await pumpTrainingApp(tester, db);
    expect(_key('today_plan_check'), findsNothing);
  });
}
