import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/recovery_providers.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/features/generate/generate_screen.dart';
import 'package:soretoday/features/workout/workout_screen.dart';

import '../support/fitbod_app.dart';
import '../support/test_database.dart';
import '../support/training_app.dart';
import '../support/workout_builders.dart';
import '../support/under_bars.dart';

/// A free workout left open since early this morning with one set
/// logged: forgotten, so Smart proposes a new one and asks about it.
final _open = Workout(
  id: 'open',
  startedAt: trainingNow.subtract(const Duration(hours: 13)),
  name: 'Arms',
  exercises: [
    WorkoutExercise(
      exerciseId: 'curl',
      sets: [
        loggedSet(
          20,
          10,
          at: trainingNow.subtract(const Duration(hours: 12, minutes: 50)),
        ),
      ],
    ),
  ],
);

void main() {
  late AppDatabase db;
  late List<(Routine, String)> started;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    await seedGymLibrary(db);
    await seedGyms(db, [homeGym], active: homeGym);
    await WorkoutRepository(db).saveAll([_open]);
    started = [];
  });
  tearDown(() => db.close());

  Future<void> openAndStart(WidgetTester tester) async {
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
          return 'open';
        }),
      ],
    );
    await pushRoute(tester, generateRoute);
    final start = find.byKey(const Key('gen_start'));
    await revealClear(tester, start);
    await tester.pumpAndSettle();
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('open_workout_sheet')), findsOneWidget);
    expect(find.text('A workout is in progress'), findsOneWidget);
    expect(find.text('Arms is not finished yet.'), findsOneWidget);
  }

  testWidgets('a generated start asks about a workout with sets in progress, '
      'and goes back into it', (tester) async {
    await openAndStart(tester);
    await tester.tap(find.text('Continue workout'));
    await tester.pumpAndSettle();

    expect(started, isEmpty);
    expect(find.byType(WorkoutScreen), findsOneWidget);
    expect(find.byType(GenerateScreen), findsNothing);
    expect((await WorkoutRepository(db).find('open'))!.completedAt, isNull);
    await closeApp(tester);
  });

  testWidgets('or finishes it and starts the generated one', (tester) async {
    await openAndStart(tester);
    await tester.tap(find.text('Finish it and start new'));
    await tester.pumpAndSettle();

    expect(started, hasLength(1));
    expect((await WorkoutRepository(db).find('open'))!.completedAt, isNotNull);
    await closeApp(tester);
  });

  testWidgets('a workout in progress opens Continue, not a new proposal', (
    tester,
  ) async {
    await WorkoutRepository(db).saveAll([
      Workout(
        id: 'now',
        startedAt: trainingNow.subtract(const Duration(minutes: 20)),
        name: 'Arms',
        exercises: [
          WorkoutExercise(
            exerciseId: 'curl',
            sets: [
              loggedSet(
                20,
                10,
                at: trainingNow.subtract(const Duration(minutes: 5)),
              ),
            ],
          ),
        ],
      ),
    ]);
    await pumpFitbodApp(tester, db);
    await pushRoute(tester, generateRoute);
    expect(find.byKey(const Key('gen_continue')), findsOneWidget);
    expect(find.byKey(const Key('gen_start')), findsNothing);
    expect(find.byKey(const Key('gen_shuffle')), findsNothing);
    await tester.tap(find.byKey(const Key('gen_continue_button')));
    await tester.pumpAndSettle();
    expect(find.byType(WorkoutScreen), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('leaving the question starts nothing', (tester) async {
    await openAndStart(tester);
    await tester.tapAt(const Offset(20, 40));
    await tester.pumpAndSettle();

    expect(started, isEmpty);
    expect(find.byType(GenerateScreen), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('gen_start'))).onPressed,
      isNotNull,
    );
    await closeApp(tester);
  });
}
