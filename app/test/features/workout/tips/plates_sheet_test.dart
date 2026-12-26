import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/settings/plates_page.dart';
import 'package:soretoday/features/workout/plates/bar_drawing.dart';
import 'package:soretoday/features/workout/plates/plates_sheet.dart';

import '../workout_harness.dart';
import 'tips_support.dart';
import '../../../support/under_bars.dart';

const _noTimer = {AppPrefs.keyTimerEnabled: false};

final _plates = find.byTooltip('Plates');

Finder _inSheet(String text) =>
    find.descendant(of: find.byType(PlatesSheet), matching: find.text(text));

String _fieldText(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field).controller!.text;

/// Types [load] as the weight of the warm-up and opens the calculator.
Future<void> _openFor(WorkoutHarness h, String load) async {
  await h.tester.enterText(h.fieldOf('warmup-0', 0), load);
  await h.tester.pump();
  await h.tap(_plates);
}

void main() {
  testWidgets('a weight that can be loaded shows the bar and its plates a '
      'side', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: _noTimer, seed: (_) => seedEarlierWorkout(h));

    // Nothing typed yet: the calculator opens for the tip, 47.5 kg.
    await h.tap(_plates);

    expect(_inSheet('Plates'), findsOneWidget);
    expect(_inSheet('Bench press'), findsOneWidget);
    expect(_inSheet('47.5 kg'), findsOneWidget);
    expect(_inSheet('Barbell 20 kg + 13.75 kg a side'), findsOneWidget);
    expect(_inSheet('1 × 10 kg'), findsOneWidget);
    expect(_inSheet('1 × 2.5 kg'), findsOneWidget);
    expect(_inSheet('1 × 1.25 kg'), findsOneWidget);
    // Three plates on each end of the drawn bar.
    expect(find.byType(PlateShape), findsNWidgets(6));
    expect(find.textContaining("can't be loaded"), findsNothing);
    expect(find.textContaining('Use '), findsNothing);
  });

  testWidgets('a weight that cannot be loaded offers the loads under and '
      'over it, and one tap uses either', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: _noTimer, seed: (_) => seedEarlierWorkout(h));
    await _openFor(h, '81');

    expect(_inSheet("81 kg can't be loaded with your plates."), findsOneWidget);
    expect(_inSheet('Use 80 kg'), findsOneWidget);
    expect(_inSheet('Use 82.5 kg'), findsOneWidget);
    // Meanwhile the sheet shows the load under it.
    expect(_inSheet('80 kg'), findsOneWidget);
    expect(_inSheet('1 × 25 kg'), findsOneWidget);
    expect(_inSheet('1 × 5 kg'), findsOneWidget);

    await h.tap(_inSheet('Use 82.5 kg'));

    expect(_fieldText(tester, h.fieldOf('warmup-0', 0)), '82.5');
    expect(find.textContaining("can't be loaded"), findsNothing);
    expect(_inSheet('82.5 kg'), findsOneWidget);
    expect(_inSheet('Barbell 20 kg + 31.25 kg a side'), findsOneWidget);
    expect(_inSheet('1 × 1.25 kg'), findsOneWidget);
  });

  testWidgets('in a gym with plates of its own, those are loaded', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: {..._noTimer, AppPrefs.keyActiveGym: 'garage'},
      seed: (_) async {
        await seedEarlierWorkout(h);
        await GymRepository(h.db).save(
          const Gym(
            id: 'garage',
            name: 'Garage',
            weights: GymWeights(plates: PlatesConfig(plates: [10, 5])),
          ),
        );
      },
    );
    // The lifter's own plates would load it with a 10 and a 1.25 a side.
    await _openFor(h, '42.5');

    expect(
      _inSheet("42.5 kg can't be loaded with your plates."),
      findsOneWidget,
    );
    expect(_inSheet('Use 40 kg'), findsOneWidget);
    expect(_inSheet('Use 50 kg'), findsOneWidget);
  });

  testWidgets('the sheet leads to the bars and plates and back', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: _noTimer, seed: (_) => seedEarlierWorkout(h));
    await h.tap(_plates);

    final link = find.byKey(const Key('plates_settings'));
    expect(
      find.descendant(of: link, matching: find.text('Change bars and plates')),
      findsOneWidget,
    );
    await revealClear(tester, link);
    await tester.pumpAndSettle();
    await h.tap(link);
    expect(find.byType(PlatesPage), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(PlatesPage), findsNothing);
    expect(_inSheet('47.5 kg'), findsOneWidget);
  });

  testWidgets('a weight under the empty bar offers the bar', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: _noTimer, seed: (_) => seedEarlierWorkout(h));
    await _openFor(h, '10');

    expect(_inSheet('10 kg is lighter than the empty bar.'), findsOneWidget);
    expect(find.textContaining('Use '), findsOneWidget);
    expect(_inSheet('No plates, just the bar.'), findsOneWidget);
    expect(find.byType(PlateShape), findsNothing);

    await h.tap(_inSheet('Use 20 kg'));

    expect(_fieldText(tester, h.fieldOf('warmup-0', 0)), '20');
    expect(find.textContaining('lighter than'), findsNothing);
    expect(_inSheet('Barbell 20 kg'), findsOneWidget);
  });

  testWidgets('the button is only on the set to do next of an exercise '
      'loaded with plates', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: _noTimer, seed: (_) => seedEarlierWorkout(h));

    // Bench press: one button, on the warm-up; then on the working set.
    expect(_plates, findsOneWidget);
    expect(
      find.descendant(of: h.row('warmup-0'), matching: _plates),
      findsOneWidget,
    );
    await h.logSet('warmup-0', load: '47.5', count: '8');
    expect(
      find.descendant(of: h.row('working-0'), matching: _plates),
      findsOneWidget,
    );
    expect(_plates, findsOneWidget);

    // A cable has no plates to count, tip or not.
    await h.tap(find.text('Cable fly'));
    expect(find.text('42.5 kg × 10-12'), findsOneWidget);
    expect(_plates, findsNothing);
  });

  testWidgets('with the calculator switched off there is no button, and '
      'the tips stay', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: {..._noTimer, AppPrefs.keyShowPlatesCalculator: false},
      seed: (_) => seedEarlierWorkout(h),
    );

    expect(_plates, findsNothing);
    expect(find.textContaining(' kg × 6-10'), findsOneWidget);
  });

  testWidgets('a lifter in pounds sees the plates in pounds, and a weight '
      'used from the sheet stays loadable', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: {..._noTimer, AppPrefs.keyWeightUnit: 'lb'},
      seed: (_) => seedEarlierWorkout(h),
    );
    await _openFor(h, '135');

    expect(
      _inSheet("135 lb can't be loaded with your plates."),
      findsOneWidget,
    );
    expect(_inSheet('Use 132.3 lb'), findsOneWidget);
    await h.tap(_inSheet('Use 137.8 lb'));
    expect(_fieldText(tester, h.fieldOf('warmup-0', 0)), '137.8');
    expect(_inSheet('1 × 44.1 lb'), findsOneWidget);

    // 137.8 lb read back from the field is 13 g short of 62.5 kg: still
    // the same load.
    await tester.tapAt(const Offset(200, 40));
    await tester.pumpAndSettle();
    expect(find.byType(PlatesSheet), findsNothing);
    await h.tap(_plates);
    expect(_inSheet('137.8 lb'), findsOneWidget);
    expect(find.textContaining("can't be loaded"), findsNothing);
  });

  testWidgets('the sheet lays out in the dark theme', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: _noTimer,
      brightness: Brightness.dark,
      seed: (_) => seedEarlierWorkout(h),
    );
    await _openFor(h, '81');

    expect(_inSheet('Plates'), findsOneWidget);
    expect(_inSheet('Use 82.5 kg'), findsOneWidget);
    await h.tap(_inSheet('Use 82.5 kg'));
    expect(_fieldText(tester, h.fieldOf('warmup-0', 0)), '82.5');
    expect(_inSheet('1 × 1.25 kg'), findsOneWidget);
  });
}
