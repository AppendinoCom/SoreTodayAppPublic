import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/wellness/readiness_answer.dart';
import 'package:soretoday/features/generate/generate_controller.dart';
import 'package:soretoday/features/generate/generate_screen.dart';

import '../../support/fake_health_store.dart';
import '../../support/fitbod_app.dart';
import '../../support/training_app.dart';
import '../body_weight/body_harness.dart';
import '../wellness/readiness_harness.dart';

/// A Low morning: a short night with a low HRV and a high night heart
/// rate against 25 ordinary nights.
Future<void> lowDay(AppDatabase db) =>
    watchNights(db, hrv: 30, nightHr: 70, asleepMinutes: 240);

/// A morning in the hold zone (Moderate under 50).
Future<void> holdDay(AppDatabase db) => watchNights(db, hrv: 53, nightHr: 55);

/// The library, the home gym and Wellness on, as the Smart screen needs.
Future<void> seedSmartDay(AppDatabase db) async {
  await seedTraining(db);
  await seedGymLibrary(db);
  await seedGyms(db, [homeGym, bigGym], active: homeGym);
  await wellnessOn(db);
}

/// The app with the Smart workout screen open.
Future<void> openSmart(WidgetTester tester, AppDatabase db) async {
  await pumpBodyApp(tester, db, health: FakeHealthStore());
  await pushRoute(tester, generateRoute);
}

ProviderContainer smartContainer(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(GenerateScreen)));

GenerateState smartShown(WidgetTester tester) =>
    smartContainer(tester).read(generateProvider)!;

/// Today's stored answer.
Future<ReadinessAnswer?> todaysAnswer(AppDatabase db) async =>
    AppPrefs.fromMap(await SettingsRepository(db).all()).wellness.planAnswers
        .on(readinessToday);
