import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/stats/exercise_sessions.dart';
import 'package:soretoday/features/exercises/exercise_rep_records_card.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

ExerciseSession _session(DateTime at, List<(double, int)> sets) =>
    ExerciseSession(
      workoutId: 'w${at.day}',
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
          child: ExerciseRepRecordsCard(sessions: sessions, unit: unit),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final day = DateTime(2026, 11, 20, 18);

  for (final brightness in Brightness.values) {
    testWidgets('lists the heaviest weight per reps ($brightness)', (
      tester,
    ) async {
      await _pump(tester, [
        _session(day, [(100, 5), (80, 8)]),
      ], brightness: brightness);
      expect(find.text('Rep records'), findsOneWidget);
      expect(find.text('5 reps'), findsOneWidget);
      expect(find.text('8 reps'), findsOneWidget);
      expect(find.text('100 kg'), findsNWidgets(5));
      expect(find.textContaining('from 5 reps'), findsNWidgets(4));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('shows in the lifter’s unit', (tester) async {
    await _pump(tester, [
      _session(day, [(100, 1)]),
    ], unit: WeightUnit.lb);
    expect(find.text('220.5 lb'), findsOneWidget);
  });

  testWidgets('is absent with nothing lifted', (tester) async {
    await _pump(tester, const []);
    expect(find.byKey(const ValueKey('rep_records')), findsNothing);
    expect(find.text('Rep records'), findsNothing);
  });
}
