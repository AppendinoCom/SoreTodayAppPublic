import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/tips/weight_grid.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/stats/exercise_sessions.dart';
import 'package:soretoday/features/exercises/exercise_one_rep_max_card.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

final _day = DateTime(2026, 11, 20, 18);

ExerciseSession _session(String id, DateTime at, List<(double, int)> sets) =>
    ExerciseSession(
      workoutId: id,
      at: at,
      sets: [
        for (final (index, (weight, reps)) in sets.indexed)
          LoggedSet(
            type: SetType.working,
            index: index,
            loggedAt: at,
            weight: weight,
            reps: reps,
          ),
      ],
    );

Future<void> _pump(
  WidgetTester tester,
  List<ExerciseSession> sessions, {
  WeightUnit unit = WeightUnit.kg,
  Brightness brightness = Brightness.light,
}) async {
  // A small phone: nothing may overflow.
  tester.view.physicalSize = const Size(320, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: appTheme(brightness),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: ExerciseOneRepMaxCard(
            sessions: sessions,
            unit: unit,
            grid: WeightGrid(unit),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String field, String text) async {
  await tester.enterText(find.byKey(ValueKey('orm.$field')), text);
  await tester.pump();
}

void main() {
  final sessions = [
    _session('w1', _day.subtract(const Duration(days: 7)), [(100, 5)]),
    // The best: 110 × 3 ≈ 121 kg. 80 × 20 would say more but is past 12.
    _session('w2', _day, [(110, 3), (80, 20)]),
  ];

  testWidgets('the best set is named with its day', (tester) async {
    await _pump(tester, sessions);

    expect(find.text('Estimated 1RM'), findsOneWidget);
    expect(find.text('121 kg'), findsOneWidget);
    expect(find.textContaining('from 110 kg × 3'), findsOneWidget);
    expect(find.textContaining('Nov 20'), findsOneWidget);
    expect(find.text('No estimate above 12 reps.'), findsOneWidget);
    // The calculator waits behind its button.
    expect(find.byKey(const ValueKey('orm.weight')), findsNothing);
  });

  testWidgets('without a set of 12 reps or fewer the calculator is open', (
    tester,
  ) async {
    await _pump(tester, [
      _session('w1', _day, [(60, 15)]),
    ], brightness: Brightness.dark);

    expect(find.text('No set of 12 reps or fewer yet.'), findsOneWidget);
    expect(find.byKey(const ValueKey('orm.weight')), findsOneWidget);
    expect(find.text('1RM ≈ –'), findsOneWidget);
  });

  testWidgets('the calculator gives the 1RM and the loads for 1 to 12 reps', (
    tester,
  ) async {
    await _pump(tester, sessions);
    await tester.tap(find.text('Calculator'));
    await tester.pumpAndSettle();

    // It starts from the best set.
    expect(find.text('1RM ≈ 121 kg'), findsOneWidget);

    await _type(tester, 'weight', '100');
    await _type(tester, 'reps', '10');
    expect(find.text('1RM ≈ 133.3 kg'), findsOneWidget);
    expect(find.text('Loads for 1 to 12 reps'), findsOneWidget);
    expect(find.text('1×'), findsOneWidget);
    expect(find.text('12×'), findsOneWidget);
    expect(find.text('132.5 kg'), findsOneWidget);
    expect(find.text('95 kg'), findsOneWidget);

    await _type(tester, 'reps', '13');
    expect(find.text('No estimate above 12 reps.'), findsNWidgets(2));
    expect(find.text('1×'), findsNothing);
  });

  testWidgets('in pounds', (tester) async {
    await _pump(tester, sessions, unit: WeightUnit.lb);

    expect(find.text('Estimated 1RM'), findsOneWidget);
    await tester.tap(find.text('Calculator'));
    await tester.pumpAndSettle();
    await _type(tester, 'weight', '225');
    await _type(tester, 'reps', '5');

    expect(find.text('Weight (lb)'), findsOneWidget);
    expect(find.text('1RM ≈ 262.5 lb'), findsOneWidget);
    expect(find.text('Loads for 1 to 12 reps'), findsOneWidget);
  });
}
