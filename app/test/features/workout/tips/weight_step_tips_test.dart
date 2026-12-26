import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import '../workout_harness.dart';
import 'tips_support.dart';

String _fieldText(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field).controller!.text;

void main() {
  testWidgets('with whole kilos picked a bar gets whole kilos too', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: {
        AppPrefs.keyTimerEnabled: false,
        AppPrefs.keyWeightStep: SuggestedWeightStep.whole.name,
      },
      seed: (_) => seedEarlierWorkout(h),
    );

    // 60 % of the 80 kg of last time is 48 kg. The lifter's step wins over
    // the plates the app assumes (no gym lists its plates here).
    expect(find.text('48 kg × 6-10'), findsOneWidget);
    expect(find.text('47.5 kg × 6-10'), findsNothing);
    expect(find.text('60% of working weight'), findsOneWidget);

    await h.tap(find.text('48 kg × 6-10'));
    expect(_fieldText(tester, h.fieldOf('warmup-0', 0)), '48');
    await h.tap(h.tickOf('warmup-0'));

    // The top of 6-8 last time: one step up is 81, not 82.5.
    expect(find.text('81 kg × 6-8'), findsOneWidget);
    expect(find.text('82.5 kg × 6-8'), findsNothing);
    expect(find.text('top reps last time'), findsOneWidget);
  });
}
