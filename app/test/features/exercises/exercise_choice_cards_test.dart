import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/domain/model/choice_scale.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/exercise_sessions.dart';
import 'package:soretoday/features/exercises/exercise_choice_cards.dart';
import 'package:soretoday/features/exercises/exercise_choice_chart.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

const _bands = ChoiceScale(
  direction: ScaleDirection.easier,
  values: [
    ChoiceValue('Yellow', color: '#F9D648'),
    ChoiceValue('Green', color: '#3E9B4F'),
    ChoiceValue('Blue', color: '#3C6FD1'),
  ],
);

ExerciseSession _session(int day, String label, int reps) => ExerciseSession(
  workoutId: 'w$day',
  at: DateTime.utc(2026, 12, day),
  sets: [
    LoggedSet(
      type: SetType.working,
      index: 0,
      loggedAt: DateTime.utc(2026, 12, day),
      weightText: label,
      reps: reps,
    ),
  ],
);

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('records and steps on the list, ${brightness.name}', (
      tester,
    ) async {
      final sessions = [
        _session(1, 'Blue', 10),
        _session(4, 'Green', 6),
        _session(7, 'Green', 9),
      ];
      await tester.pumpWidget(
        MaterialApp(
          theme: appTheme(brightness),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ListView(
              children: [
                ExerciseChoiceRecords(sessions: sessions, scale: _bands),
                ExerciseChoiceProgress(sessions: sessions, scale: _bands),
              ],
            ),
          ),
        ),
      );
      expect(find.text('HARDEST VALUE'), findsOneWidget);
      expect(find.text('9 reps'), findsNWidgets(2));
      expect(find.text('10 reps'), findsOneWidget);
      // Rows from Blue (easiest) to Yellow, one above the hardest used.
      final chart = find.byType(ChoiceStepChart);
      for (final label in ['Yellow', 'Green', 'Blue']) {
        expect(
          find.descendant(of: chart, matching: find.text(label)),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull);
    });
  }
}
