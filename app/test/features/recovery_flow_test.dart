import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/features/common/recovery/body_figure.dart';
import 'package:soretoday/features/common/recovery/body_shapes.dart';
import 'package:soretoday/features/generate/generate_screen.dart';
import 'package:soretoday/features/recovery/recovery_screen.dart';
import 'package:soretoday/features/recovery/recovery_widgets.dart';

import '../support/app_harness.dart';
import '../support/fitbod_app.dart';
import '../support/test_database.dart';
import '../support/training_app.dart';
import '../support/workout_builders.dart';
import '../support/under_bars.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  /// Six hard sets of the bench press at noon of the day before.
  Future<void> benchYesterday() => WorkoutRepository(db).saveAll([
    workoutOn(
      DateTime(2026, 12, 4),
      {
        'press': [for (var i = 0; i < 6; i++) loggedSet(80, 8)],
      },
      id: 'yesterday',
      lasted: const Duration(minutes: 40),
    ),
  ]);

  String detail(WidgetTester tester) => tester
      .widgetList<Text>(
        find.descendant(
          of: find.byKey(const Key('recovery_detail')),
          matching: find.byType(Text),
        ),
      )
      .map((text) => text.data)
      .join(' / ');

  testWidgets('a rested lifter sees a fresh map and can ask about a muscle', (
    tester,
  ) async {
    await seedTraining(db);
    await pumpFitbodApp(tester, db);
    await pushRoute(tester, recoveryRoute);

    expect(find.byType(RecoveryScreen), findsOneWidget);
    expect(find.byType(BodyFigure), findsNWidgets(2));
    expect(
      detail(tester),
      'Everything is fresh / Train and the map shows what needs rest.',
    );

    final quads = find.widgetWithText(MuscleRow, 'Quads');
    await scrollClear(tester, quads, 300);
    await revealClear(tester, quads);
    await tester.pumpAndSettle();
    await tester.tap(quads);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 3000));
    await tester.pumpAndSettle();
    expect(detail(tester), 'Quads · 100 % / Fresh');
    await closeApp(tester);
  });

  testWidgets('what was trained yesterday still recovers, and a tap on the '
      'figure tells how long', (tester) async {
    await seedTraining(db);
    await benchYesterday();
    await pumpFitbodApp(tester, db);
    await pushRoute(tester, recoveryRoute);

    expect(detail(tester), startsWith('Recovering: Chest'));
    expect(detail(tester), contains('Fresh: '));
    expect(detail(tester), contains('Legs'));

    // The chest sits high on the front figure, right of the middle.
    final figure = find.byKey(const Key('recovery_figure_front'));
    final box = tester.getRect(figure);
    final scale = box.width / bodyFigureSize.width;
    await tester.tapAt(box.topLeft + const Offset(59, 46) * scale);
    await tester.pumpAndSettle();
    // Six of the eight sets that exhaust it, 21 hours of the three days
    // it takes rested: 54 % fresh, whole again in 33 hours.
    expect(detail(tester), 'Chest · 54 % / fresh in 1 d 9 h');

    // The same tap again lets go of the muscle.
    await tester.tapAt(box.topLeft + const Offset(59, 46) * scale);
    await tester.pumpAndSettle();
    expect(detail(tester), startsWith('Recovering: Chest'));

    await tester.tap(find.byKey(const Key('recovery_generate')));
    await tester.pumpAndSettle();
    expect(find.byType(GenerateScreen), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('recovery is a tap from the week on Today, with a program '
      'or without, and a row under Progress → More', (tester) async {
    await seedTraining(db);
    await pumpFitbodApp(tester, db);
    await revealClear(
      tester,
      find.byKey(const ValueKey('week_strip_recovery')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('week_strip_recovery')));
    await tester.pumpAndSettle();
    expect(find.byType(RecoveryScreen), findsOneWidget);
    await closeApp(tester);

    final programs = ProgramRepository(db);
    await programs.activate('p', cycle: 1, at: trainingNow);
    await programs.setPaused('p', trainingNow);
    await pumpFitbodApp(tester, db);
    expect(find.byKey(const ValueKey('week_strip_recovery')), findsOneWidget);
    await openTab(tester, 'Progress');
    final row = find.byKey(const Key('progress_more_recovery'));
    await scrollClear(tester, row, 300);
    expect(row, findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('Progress → More opens recovery, and recovery a Smart '
      'workout', (tester) async {
    await seedFixture(db);
    await pumpApp(tester, db);
    await openTab(tester, 'Progress');

    final row = find.byKey(const Key('progress_more_recovery'));
    await scrollClear(tester, row, 300);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byType(RecoveryScreen), findsOneWidget);
    await revealClear(tester, find.byKey(const Key('recovery_generate')));
    await tester.tap(find.byKey(const Key('recovery_generate')));
    await tester.pumpAndSettle();
    expect(find.byType(GenerateScreen), findsOneWidget);
    await closeApp(tester);
  });
}
