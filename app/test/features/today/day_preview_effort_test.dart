import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/program_resolver.dart';
import 'package:soretoday/features/common/effort_shown.dart';
import 'package:soretoday/features/common/formatting.dart';
import 'package:soretoday/features/today/today_day_parts.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

Program _program(EffortTracking? effort) => Program.fromJson({
  'id': 'p',
  'name': 'P',
  'effort': ?effort?.name,
  'exercises': [
    {'id': 'press', 'name': 'Bench press'},
  ],
  'days': [
    {
      'id': 'd1',
      'name': 'Upper',
      'slots': [
        {
          'id': 's',
          'exercise': 'press',
          'sets': [
            {'x': 3, 'reps': '6-8', 'rir': 1},
          ],
        },
      ],
    },
  ],
});

Future<void> _pump(
  WidgetTester tester,
  Program program, {
  required bool setting,
}) => tester.pumpWidget(
  ProviderScope(
    overrides: [trackEffortProvider.overrideWithValue(setting)],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: DayExerciseList(
          plan: resolveProgramDay(program, 1, 'd1'),
          exercises: {for (final e in program.exercises) e.id: e},
        ),
      ),
    ),
  ),
);

/// The day Today shows of a program follows the program's own choice of
/// effort tracking, not only the app's setting.
void main() {
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  }

  testWidgets('a program that tracks effort shows its targets with the '
      'setting off', (tester) async {
    await _pump(tester, _program(EffortTracking.on), setting: false);
    expect(find.textContaining(unbroken('RIR 1')), findsOneWidget);
    await close(tester);
  });

  testWidgets('a program that does not track effort shows none with the '
      'setting on', (tester) async {
    await _pump(tester, _program(EffortTracking.off), setting: true);
    expect(find.textContaining('6-8'), findsOneWidget);
    expect(find.textContaining('RIR'), findsNothing);
    await close(tester);
  });

  testWidgets('a program that follows the setting does so', (tester) async {
    await _pump(tester, _program(null), setting: false);
    expect(find.textContaining('RIR'), findsNothing);
    await _pump(tester, _program(null), setting: true);
    expect(find.textContaining(unbroken('RIR 1')), findsOneWidget);
    await close(tester);
  });
}
