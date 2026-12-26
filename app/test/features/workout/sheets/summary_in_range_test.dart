import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/domain/cardio/guided_result.dart';
import 'package:soretoday/domain/cardio/guided_session.dart';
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

WorkoutSummary _summary({GuidedResult? guided}) => WorkoutSummary(
  duration: const Duration(minutes: 15),
  exerciseCount: 1,
  setCount: 3,
  volume: 0,
  recordExerciseIds: const [],
  guided: guided,
);

void main() {
  testWidgets('a guided session says how long it stayed in range', (
    tester,
  ) async {
    await _open(
      tester,
      _summary(
        guided: (
          intent: GuidedIntent.fatBurn,
          range: (inRange: 540, measured: 600),
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('summary_in_range'))).data,
      'Fat burn: 9 of 10 min in range',
    );
  });

  testWidgets('any other workout has no such line', (tester) async {
    await _open(tester, _summary());
    expect(find.byKey(const Key('summary_in_range')), findsNothing);
  });
}
