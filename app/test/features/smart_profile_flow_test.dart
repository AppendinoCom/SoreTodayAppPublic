import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/features/generate/adapted_day_offer.dart';
import 'package:soretoday/features/generate/generate_controller.dart';
import 'package:soretoday/features/generate/generate_screen.dart';
import 'package:soretoday/features/generate/profile/training_profile_screen.dart';
import 'package:soretoday/features/workout/workout_screen.dart';

import '../support/fitbod_app.dart';
import '../support/reveal.dart';
import '../support/test_database.dart';
import '../support/training_app.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    await seedGymLibrary(db);
    await seedGyms(db, [homeGym, bigGym], active: homeGym);
  });
  tearDown(() => db.close());

  Future<void> tapKey(WidgetTester tester, String key) async {
    final target = find.byKey(Key(key));
    await reveal(tester, target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('the profile is set in its screen and the session follows it', (
    tester,
  ) async {
    await pumpFitbodApp(tester, db);
    await pushRoute(tester, generateRoute);
    expect(
      find.text('Set your goal and experience for better sessions'),
      findsOneWidget,
    );
    await tapKey(tester, 'gen_profile_line');
    expect(find.byType(TrainingProfileScreen), findsOneWidget);

    await tapKey(tester, 'profile_goal');
    await tester.tap(find.text('Get stronger').last);
    await tester.pumpAndSettle();
    // Step the days a week to 4.
    String days() => tester
        .widget<Text>(find.byKey(const ValueKey('profile_days_value')))
        .data!;
    while (days() != '4') {
      await tapKey(
        tester,
        int.parse(days()) > 4 ? 'profile_days_minus' : 'profile_days_plus',
      );
    }
    await tapKey(tester, 'profile_rir');
    expect(
      find.text('Auto trains Upper / lower at 4 days a week'),
      findsOneWidget,
    );
    final stored = TrainingProfile.fromJson(
      (await SettingsRepository(db).all())[TrainingProfile.settingsKey],
    );
    expect(stored.goal, TrainingGoal.getStronger);
    expect(stored.daysPerWeek, 4);
    expect(stored.prescribeRir, isTrue);

    await tester.pageBack();
    await tester.pumpAndSettle();
    final state = ProviderScope.containerOf(
      tester.element(find.byType(GenerateScreen)),
    ).read(generateProvider)!;
    expect(find.text('Goal: Get stronger'), findsOneWidget);
    final working = state.workout.routine.slots
        .expand((s) => s.sets)
        .where((s) => s.type == SetType.working);
    expect(working.map((s) => s.rir), everyElement(isNotNull));
    await closeApp(tester);
  });

  testWidgets('settings lead to the profile', (tester) async {
    await pumpFitbodApp(tester, db);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'settings_training_profile');
    expect(find.byType(TrainingProfileScreen), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets("Today's Smart offer adjusts in the Smart workout", (
    tester,
  ) async {
    await pumpFitbodApp(tester, db);
    await tapKey(tester, 'today_smart_adjust');
    expect(find.byType(GenerateScreen), findsOneWidget);
    await closeApp(tester);
  });

  group('a program day in a gym that lacks its equipment', () {
    const sets = [
      PlannedSet(reps: RepTarget.range(6, 8)),
      PlannedSet(reps: RepTarget.range(6, 8)),
    ];

    setUp(() async {
      final programs = ProgramRepository(db);
      await programs.save(
        const Program(
          id: 'barbell',
          name: 'Barbell Basics',
          days: [
            Routine(
              id: 'a',
              name: 'Day A',
              slots: [
                Slot(id: 'sq', exerciseId: 'lib.0043', sets: sets),
                Slot(id: 'cu', exerciseId: 'lib.0294', sets: sets),
              ],
            ),
          ],
        ),
      );
      await programs.activate('barbell', cycle: 1, at: trainingNow);
    });

    testWidgets('is offered adapted and starts as the program day', (
      tester,
    ) async {
      final started = <AdaptedDayOffer>[];
      await pumpFitbodApp(
        tester,
        db,
        overrides: [
          startAdaptedDayProvider.overrideWithValue((offer) async {
            started.add(offer);
            return 'adapted-1';
          }),
        ],
      );
      await pushRoute(tester, generateRoute);
      expect(find.byKey(const Key('gen_adapted')), findsOneWidget);
      expect(
        find.text("Today's program day, adapted to this gym"),
        findsOneWidget,
      );
      expect(find.text('Barbell Full Squat → Dumbbell Goblet Squat'), findsOne);

      await tapKey(tester, 'gen_adapted_start');
      await tester.pump(const Duration(milliseconds: 400));
      final offer = started.single;
      expect(offer.isPaused, isFalse);
      expect(offer.day.routine.slots.map((s) => s.exerciseId), [
        'lib.1760',
        'lib.0294',
      ]);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(WorkoutScreen), findsOneWidget);
      await closeApp(tester);
    });

    testWidgets('is not offered in a gym that has everything', (tester) async {
      await seedGyms(db, [homeGym, bigGym], active: bigGym);
      await pumpFitbodApp(tester, db);
      await pushRoute(tester, generateRoute);
      expect(find.byKey(const Key('gen_adapted')), findsNothing);
      await closeApp(tester);
    });

    testWidgets('logs the swaps into the program day', (tester) async {
      await pumpFitbodApp(tester, db);
      await pushRoute(tester, generateRoute);
      await tapKey(tester, 'gen_adapted_start');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(WorkoutScreen), findsOneWidget);
      final rows = await db.select(db.workoutExercises).get();
      expect(rows.where((r) => r.slotId == 'sq').map((r) => r.exerciseId), [
        'lib.1760',
      ]);
      final workouts = await db.select(db.workouts).get();
      expect(workouts.where((w) => w.id == rows.first.workoutId), isNotEmpty);
      await closeApp(tester);
    });
  });
}
