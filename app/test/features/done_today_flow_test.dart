import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/health/health_log.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/cardio/cardio_entry.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';

import '../support/fitbod_app.dart';
import '../support/test_database.dart';
import '../support/training_app.dart';
import '../support/workout_builders.dart';

/// The run of the library, there already (the test reads no assets).
const _run = Exercise(
  id: 'lib.0685',
  name: 'Run',
  primaryMuscles: ['Cardio'],
  libraryId: '0685',
  inputMode: SetInputMode.distance,
  source: ExerciseSource.library,
);

/// A run of Apple's Workout app this morning, imported from Apple Health:
/// 5.2 km in 31 minutes.
Future<void> _importedRun(AppDatabase db, {int effortMinutes = 31}) async {
  final start = trainingNow.subtract(const Duration(hours: 2));
  await WorkoutRepository(db).saveAll([
    cardioEntryWorkout(
      CardioEntry(
        modality: CardioModality.outdoorRun,
        start: start,
        seconds: effortMinutes * 60,
        meters: 5200,
      ),
      id: 'hk-run',
      name: 'Run',
      exerciseId: _run.id,
    ),
  ]);
  await HealthLog(db).mark(HealthRecordKind.workoutImported, 'hk-run', start);
}

/// Bench presses this morning, finished: a workout called Push, or the
/// day of a program at [position].
Future<void> _liftedThisMorning(AppDatabase db, {ProgramPosition? position}) {
  final start = trainingNow.subtract(const Duration(hours: 2));
  return WorkoutRepository(db).saveAll([
    Workout(
      id: 'lift',
      startedAt: start,
      completedAt: start.add(const Duration(minutes: 52)),
      name: position == null ? 'Push' : null,
      position: position,
      exercises: [
        WorkoutExercise(
          exerciseId: 'press',
          sets: [
            for (var i = 0; i < 3; i++)
              loggedSet(
                80,
                8,
                index: i,
                at: start.add(Duration(minutes: i)),
              ),
          ],
        ),
      ],
    ),
  ]);
}

String _startLabel(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(
        of: find.byKey(const Key('gen_start')),
        matching: find.byType(Text),
      ),
    )
    .data!;

String _pill(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('proposal_day')),
        matching: find.byType(Text),
      ),
    )
    .data!;

String _why(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const ValueKey('day_advice_why'))).data!;

String _basis(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const ValueKey('day_advice_basis'))).data!;

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    await seedGymLibrary(db);
    await seedGyms(db, [homeGym], active: homeGym);
    await ExerciseRepository(db).saveAll(const [_run]);
  });
  tearDown(() => db.close());

  group('Smart workout', () {
    testWidgets('nothing done today: a workout for today, said why', (
      tester,
    ) async {
      await pumpFitbodApp(tester, db);
      await pushRoute(tester, generateRoute);
      expect(_pill(tester), 'Today');
      expect(_why(tester), 'For today: you haven\'t lifted yet today.');
      expect(_basis(tester), 'Based on your recovery.');
      expect(find.byKey(const ValueKey('today_done_strength')), findsNothing);
      expect(_startLabel(tester), 'Start workout');
      await closeApp(tester);
    });

    testWidgets('after lifting today no workout is proposed: what today has, '
        'the next day, and quiet ways to see it or train again', (
      tester,
    ) async {
      await _liftedThisMorning(db);
      await pumpFitbodApp(tester, db);
      await pushRoute(tester, generateRoute);

      expect(find.byKey(const ValueKey('today_done_strength')), findsOne);
      expect(find.text('Done for today'), findsOneWidget);
      expect(find.text('Push · 52 min'), findsOneWidget);
      expect(_pill(tester), 'Tomorrow · Sunday');
      expect(
        _why(tester),
        'For tomorrow · Sunday: you already trained Push today.',
      );
      expect(
        _basis(tester),
        'Based on what you trained today and your recovery.',
      );
      expect(find.byKey(const Key('gen_start')), findsNothing);
      expect(find.byKey(const Key('gen_shuffle')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('gen_see_next')));
      await tester.pumpAndSettle();
      expect(_pill(tester), 'Tomorrow · Sunday');
      expect(_startLabel(tester), 'Start early');

      await tester.tap(find.byKey(const ValueKey('gen_hide_next')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('gen_start')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('gen_again_today')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('gen_again')), findsOneWidget);
      // They are only taken later, never left out.
      expect(
        find.text(
          'Muscles you trained earlier today give way to the others, unless '
          'you pick them.',
        ),
        findsOneWidget,
      );
      expect(_pill(tester), 'Today');
      expect(_startLabel(tester), 'Start workout');

      await tester.tap(find.byKey(const ValueKey('gen_back_to_next')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('today_done_strength')), findsOne);
      await closeApp(tester);
    });

    testWidgets('a program day done today is called by its name', (
      tester,
    ) async {
      // Regression: it carries no name of its own and read "Workout".
      await _liftedThisMorning(
        db,
        position: const ProgramPosition(
          programId: 'p',
          cycle: 1,
          weekNumber: 1,
          dayId: 'd1',
        ),
      );
      await pumpFitbodApp(tester, db);
      await pushRoute(tester, generateRoute);

      expect(find.text('Push · 52 min'), findsOneWidget);
      expect(
        _why(tester),
        'For tomorrow · Sunday: you already trained Push today.',
      );
      await closeApp(tester);
    });

    testWidgets(
      'after a run imported from Apple Health no workout is proposed for '
      'today; training anyway counts the run',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      (tester) async {
        await _importedRun(db);
        await pumpFitbodApp(tester, db);
        await pushRoute(tester, generateRoute);

        expect(find.byKey(const ValueKey('today_done_strength')), findsOne);
        expect(
          find.text('Run outside · 5.2 km · 31 min today, from Apple Health'),
          findsOneWidget,
        );
        expect(
          _why(tester),
          'For tomorrow · Sunday: today\'s Run outside · 5.2 km · 31 min '
          'from Apple Health already counts as today\'s training.',
        );
        expect(
          _basis(tester),
          'Based on what you trained today (Apple Health included) and '
          'your recovery.',
        );
        expect(find.byKey(const Key('gen_start')), findsNothing);

        await tester.tap(find.byKey(const ValueKey('gen_again_today')));
        await tester.pumpAndSettle();
        expect(_pill(tester), 'Today');
        final ahead = find.text(
          'No cardio block: Run outside · 5.2 km · 31 min today',
        );
        await tester.scrollUntilVisible(
          ahead,
          200,
          scrollable: find
              .descendant(
                of: find.byKey(const Key('gen_list')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(ahead, findsOneWidget);
        await closeApp(tester);
      },
    );
  });

  group('Cardio', () {
    testWidgets('nothing done today: today\'s session to start, said why', (
      tester,
    ) async {
      await pumpFitbodApp(tester, db);
      await pushRoute(tester, cardioRoute);
      expect(find.byKey(const ValueKey('today_done_cardio')), findsNothing);
      expect(_pill(tester), 'Today');
      expect(_why(tester), 'For today: no cardio yet today.');
      expect(find.byKey(const Key('cardio_start')), findsOneWidget);
      await closeApp(tester);
    });

    testWidgets(
      'after a run imported from Apple Health no session is suggested: '
      'the run, the next day, more today as a quiet choice',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      (tester) async {
        await _importedRun(db);
        await pumpFitbodApp(tester, db);
        await pushRoute(tester, cardioRoute);

        expect(find.byKey(const ValueKey('today_done_cardio')), findsOne);
        expect(
          find.text('Run outside · 5.2 km · 31 min today, from Apple Health'),
          findsOneWidget,
        );
        expect(_pill(tester), 'Tomorrow · Sunday');
        expect(
          _why(tester),
          'For tomorrow · Sunday: today\'s Run outside · 5.2 km · 31 min '
          'from Apple Health already covers today\'s cardio.',
        );
        expect(find.byKey(const Key('cardio_suggestion')), findsNothing);
        expect(find.byKey(const Key('cardio_start')), findsNothing);
        expect(
          find.byKey(const ValueKey('today_done_easy_only')),
          findsNothing,
        );

        await tester.tap(find.byKey(const Key('cardio_more_today')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('cardio_start')), findsOneWidget);

        await tester.tap(find.byKey(const Key('cardio_see_next')));
        await tester.pumpAndSettle();
        expect(find.text('NEXT CARDIO · TOMORROW · SUNDAY'), findsOneWidget);
        expect(find.byKey(const Key('cardio_start')), findsNothing);
        await closeApp(tester);
      },
    );

    testWidgets('after lifting late in the week the weekly cardio still '
        'asks for today, and says so', (tester) async {
      // Saturday: the week's cardio does not fit into Sunday alone.
      await _liftedThisMorning(db);
      await pumpFitbodApp(tester, db);
      await pushRoute(tester, cardioRoute);
      expect(find.byKey(const ValueKey('today_done_cardio')), findsNothing);
      expect(_pill(tester), 'Today');
      expect(
        _why(tester),
        'For today: this week\'s cardio won\'t fit into the days left '
        'otherwise.',
      );
      expect(find.byKey(const Key('cardio_start')), findsOneWidget);
      await closeApp(tester);
    });

    testWidgets('after a long run more today is easy only', (tester) async {
      await _importedRun(db, effortMinutes: 75);
      await pumpFitbodApp(tester, db);
      await pushRoute(tester, cardioRoute);
      expect(find.byKey(const ValueKey('today_done_easy_only')), findsOne);
      await tester.tap(find.byKey(const Key('cardio_more_today')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Easy'), findsWidgets);
      await closeApp(tester);
    });
  });
}
