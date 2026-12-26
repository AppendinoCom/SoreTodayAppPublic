import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/recovery_providers.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/generator/session_target.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/profile/exercise_preference.dart';
import 'package:soretoday/features/exercises/exercise_picker_screen.dart';
import 'package:soretoday/features/generate/generate_controller.dart';
import 'package:soretoday/features/generate/generate_screen.dart';
import 'package:soretoday/features/generate/generate_widgets.dart';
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

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(GenerateScreen)));

  GenerateState shown(WidgetTester tester) =>
      container(tester).read(generateProvider)!;

  List<String> names(WidgetTester tester) => [
    for (final pick in shown(tester).workout.picks) pick.exercise.name,
  ];

  Future<void> tapKey(WidgetTester tester, String key) async {
    final target = find.byKey(Key(key));
    await reveal(tester, target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  /// Chooses what to train today in the sheet of the "Today" row.
  Future<void> chooseFocus(WidgetTester tester, String focus) async {
    await tapKey(tester, 'gen_choice');
    await tester.tap(find.byKey(Key('gen_focus_$focus')));
    await tester.pumpAndSettle();
  }

  /// Steps the Time row to [minutes].
  Future<void> setMinutes(WidgetTester tester, int minutes) async {
    while (shown(tester).minutes != minutes) {
      await tapKey(
        tester,
        shown(tester).minutes > minutes
            ? 'gen_minutes_minus'
            : 'gen_minutes_plus',
      );
    }
  }

  Future<void> openMenu(WidgetTester tester, int index, String item) async {
    await tapKey(tester, 'gen_more_$index');
    await tester.tap(find.text(item).last);
    await tester.pumpAndSettle();
  }

  testWidgets('a session is proposed for the gym with targets and weights', (
    tester,
  ) async {
    await pumpFitbodApp(tester, db);
    await pushRoute(tester, generateRoute);

    expect(find.byType(GenerateScreen), findsOneWidget);
    expect(find.text('Smart workout'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    final proposal = shown(tester).workout;
    expect(proposal.picks, isNotEmpty);
    // Why and how long, below the day it is for.
    await reveal(tester, find.byKey(const Key('gen_why')));
    expect(find.byKey(const Key('gen_why')), findsOneWidget);
    expect(find.textContaining('% recovered'), findsWidgets);
    expect(find.textContaining('% · 0/'), findsWidgets);
    expect(find.textContaining('of 60 min'), findsOneWidget);
    await reveal(tester, find.byKey(const Key('gen_replace_0')));
    expect(find.byType(PickCard), findsWidgets);
    for (final pick in proposal.picks) {
      expect(
        pick.exercise.equipment.toSet().difference({
          'dumbbell',
          'bench',
          'bodyweight',
        }),
        isEmpty,
        reason: pick.exercise.name,
      );
    }
    // No RIR unless the profile asks for it.
    expect(
      proposal.routine.slots.expand((slot) => slot.sets).map((set) => set.rir),
      everyElement(isNull),
    );
    // Dumbbells get a light first weight.
    expect(find.byKey(const Key('gen_load_0')), findsOneWidget);
    expect(find.byKey(const Key('gen_start')), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('the proposal follows the gym, the time and the choice', (
    tester,
  ) async {
    await pumpFitbodApp(tester, db);
    await pushRoute(tester, generateRoute);

    await chooseFocus(tester, 'legs');
    expect(shown(tester).choice, isA<SplitSession>());
    expect(names(tester).where((name) => name.contains('Barbell')), isEmpty);

    // The other gym has a barbell.
    await tapKey(tester, 'gen_gym');
    await tester.tap(find.text('Iron Works'));
    await tester.pumpAndSettle();
    expect(shown(tester).gym?.id, 'big');
    await chooseFocus(tester, 'fullBody');
    final long = names(tester).length;

    await setMinutes(tester, 20);
    expect(shown(tester).minutes, 20);
    expect(names(tester).length, lessThanOrEqualTo(long));
    expect(shown(tester).workout.seconds, lessThanOrEqualTo(21 * 60));

    // Hand-picked muscles.
    await tapKey(tester, 'gen_choice');
    await tester.tap(find.byKey(const Key('gen_choice_muscles')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('choice_option_Biceps')));
    await tester.tap(find.byKey(const Key('choice_option_Triceps')));
    await tester.tap(find.byKey(const Key('choice_option_Chest')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('choice_list_done')));
    await tester.pumpAndSettle();
    expect(shown(tester).choice, isA<MuscleSession>());
    expect((shown(tester).choice as MuscleSession).muscles, [
      'Chest',
      'Biceps',
      'Triceps',
    ]);
    // The row shows what is picked, on one line.
    expect(find.text('Chest, Biceps +1'), findsOneWidget);
    expect(find.text('The muscles you picked'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('exercises are tuned, marked, saved and the workout started', (
    tester,
  ) async {
    final started = <(Routine, String)>[];
    await pumpFitbodApp(
      tester,
      db,
      overrides: [
        startGeneratedWorkoutProvider.overrideWithValue((
          plan,
          name, {
          readiness,
        }) async {
          started.add((plan, name));
          return 'generated-1';
        }),
      ],
    );
    await pushRoute(tester, generateRoute);
    await tapKey(tester, 'gen_gym');
    await tester.tap(find.text('Iron Works'));
    await tester.pumpAndSettle();
    await chooseFocus(tester, 'upper');
    final first = names(tester);
    expect(first.length, greaterThan(2));

    // A substitute from the sheet.
    final substitutes = container(tester)
        .read(generateProvider.notifier)
        .substitutesFor(0);
    expect(substitutes, isNotEmpty);
    await tapKey(tester, 'gen_replace_0');
    await tester.tap(find.text(substitutes.first.name).last);
    await tester.pumpAndSettle();
    expect(names(tester).first, substitutes.first.name);

    // Five sets, then moved down.
    await openMenu(tester, 0, 'Change sets');
    await tester.tap(find.text('5 sets').last);
    await tester.pumpAndSettle();
    int working(int index) =>
        shown(tester).workout.routine.slots[index].sets
            .where((s) => s.type != SetType.warmup)
            .length;
    expect(working(0), 5);
    await openMenu(tester, 0, 'Move down');
    expect(names(tester)[1], substitutes.first.name);
    expect(working(1), 5);

    // "Recommend less" keeps it here and is remembered.
    final second = names(tester)[1];
    await openMenu(tester, 1, 'Recommend less');
    expect(names(tester)[1], second);
    expect(find.text('$second will come up less often'), findsOneWidget);

    // "Don't recommend again" swaps it out and is remembered.
    final third = shown(tester).workout.picks[2].exercise;
    await openMenu(tester, 2, "Don't recommend again");
    expect(names(tester), isNot(contains(third.name)));
    final settings = await SettingsRepository(db).all();
    expect(
      settings[ExercisePreferences.settingsKeyOf(third.id)],
      ExercisePreference.never.name,
    );

    // One from the library is added.
    await tapKey(tester, 'gen_add');
    expect(find.byType(ExercisePickerScreen), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('exercise_picker_search')),
      'crunch',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Crunch Floor'));
    await tester.pumpAndSettle();
    expect(names(tester).last, 'Crunch Floor');

    // Kept as a routine.
    await tapKey(tester, 'gen_save');
    final routines = await RoutineRepository(db).all();
    expect(routines.single.routine.name, 'Upper');
    expect(
      routines.single.routine.slots.map((s) => s.exerciseId),
      shown(tester).workout.routine.slots.map((s) => s.exerciseId),
    );

    final changed = names(tester);
    await tapKey(tester, 'gen_start');
    await tester.pump(const Duration(milliseconds: 400));
    final (plan, name) = started.single;
    expect(name, 'Smart · Upper');
    expect(plan.slots, hasLength(changed.length));
    expect(plan.progression, isNotNull);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(WorkoutScreen), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('it starts when opened straight, with Today not built', (
    tester,
  ) async {
    await pumpFitbodApp(tester, db);
    GoRouter.of(tester.element(find.byType(FloatingTabBar))).go(generateRoute);
    await tester.pumpAndSettle();
    expect(find.byType(FloatingTabBar), findsNothing);
    // New data (a sync, an import) rebuilds the open-workout lookup.
    container(tester).read(dataEpochProvider.notifier).bump();
    await tester.pumpAndSettle();

    await tapKey(tester, 'gen_start');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(WorkoutScreen), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a smart workout is trained as a workout of its own', (
    tester,
  ) async {
    await pumpFitbodApp(tester, db);
    await pushRoute(tester, generateRoute);
    await chooseFocus(tester, 'upper');
    await setMinutes(tester, 30);
    final proposed = shown(tester).workout.routine;

    await tapKey(tester, 'gen_start');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(WorkoutScreen), findsOneWidget);

    final open = (await WorkoutRepository(
      db,
    ).openFreeWorkout(since: trainingNow.subtract(const Duration(hours: 1))))!;
    expect(open.isFree, isTrue);
    expect(open.name, 'Smart · Upper');
    expect(open.routineId, isNull);
    expect(
      [for (final slot in open.plan!.slots) slot.exerciseId],
      [for (final slot in proposed.slots) slot.exerciseId],
    );
    await closeApp(tester);
  });

  testWidgets('a shuffle makes a whole new proposal', (tester) async {
    await pumpFitbodApp(tester, db);
    await pushRoute(tester, generateRoute);
    await tapKey(tester, 'gen_gym');
    await tester.tap(find.text('Iron Works'));
    await tester.pumpAndSettle();
    final seen = <String>{names(tester).join('|')};
    for (var i = 0; i < 4; i++) {
      await tapKey(tester, 'gen_shuffle');
      seen.add(names(tester).join('|'));
    }
    expect(seen.length, greaterThan(1));
    await closeApp(tester);
  });
}
