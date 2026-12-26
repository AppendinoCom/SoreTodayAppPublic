import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/domain/cardio/cardio_progress.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/workout_sheet/workout_summary.dart';
import 'package:soretoday/features/common/cardio_text.dart';
import 'package:soretoday/features/workout/sheets/summary_sheet.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

Future<void> _open(WidgetTester tester, WorkoutSummary summary) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [distanceUnitProvider.overrideWithValue(DistanceUnit.km)],
      child: MaterialApp(
        theme: appTheme(Brightness.light),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showSummarySheet(
                context,
                summary: summary,
                exercises: const {},
                unit: WeightUnit.kg,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

const _intervals = CardioDone(
  blocksDone: 2,
  blocks: 4,
  roundsDone: 1,
  rounds: 7,
  doneSeconds: 2160,
  plannedSeconds: 2670,
);

void main() {
  // Reported: a run's summary read as weights (VOLUME 0 kg,
  // SETS 2) and showed two times that disagreed (0 min, 0:14).
  testWidgets('a workout of cardio alone reads as a session', (tester) async {
    await _open(
      tester,
      const WorkoutSummary(
        duration: Duration(minutes: 38, seconds: 5),
        exerciseCount: 1,
        setCount: 0,
        volume: 0,
        recordExerciseIds: [],
        isCardioOnly: true,
        cardio: CardioTotals(seconds: 2160, meters: 5200, heartRate: 141),
        cardioDone: _intervals,
      ),
    );
    for (final gone in ['VOLUME', 'SETS', 'EXERCISES', 'CARDIO TIME']) {
      expect(find.text(gone), findsNothing, reason: gone);
    }
    expect(find.text('TIME'), findsOneWidget);
    // One time: the workout's own, as a clock, as its header shows it.
    expect(find.text('38:05'), findsOneWidget);
    expect(find.text('36:00'), findsNothing);
    expect(find.text('5.2 km'), findsOneWidget);
    expect(find.text('141 bpm'), findsOneWidget);
    expect(find.text('INTERVALS'), findsOneWidget);
    expect(find.text('1 of 7 rounds'), findsOneWidget);
  });

  testWidgets('a session without intervals says its blocks done', (
    tester,
  ) async {
    await _open(
      tester,
      const WorkoutSummary(
        duration: Duration(minutes: 30),
        exerciseCount: 1,
        setCount: 0,
        volume: 0,
        recordExerciseIds: [],
        isCardioOnly: true,
        cardio: CardioTotals(seconds: 1500),
        cardioDone: CardioDone(
          blocksDone: 2,
          blocks: 3,
          roundsDone: 0,
          rounds: 0,
          doneSeconds: 1500,
          plannedSeconds: 2400,
        ),
      ),
    );
    expect(find.text('2 of 3 blocks'), findsOneWidget);
    expect(find.text('DISTANCE'), findsNothing);
  });

  testWidgets('lifting with cardio keeps volume and sets, one clock', (
    tester,
  ) async {
    await _open(
      tester,
      const WorkoutSummary(
        duration: Duration(minutes: 62),
        exerciseCount: 4,
        setCount: 12,
        volume: 5400,
        recordExerciseIds: [],
        cardio: CardioTotals(seconds: 900, meters: 2500),
      ),
    );
    expect(find.text('VOLUME'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('1 h 02 min'), findsOneWidget);
    // The cardio time reads as the workout's time does.
    expect(find.text('15 min'), findsOneWidget);
  });
}
