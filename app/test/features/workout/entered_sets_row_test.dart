import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/workout/entered_sets.dart';
import 'package:soretoday/features/workout/set_row.dart';

import 'workout_harness.dart';

const _first = (type: SetType.working, index: 0);

/// What is typed into a set row and not ticked reaches the watch's state
/// (`enteredSetsProvider`) once typing pauses or the field is left.
void main() {
  testWidgets('a set row tells what was typed, after a pause or on leaving '
      'the field, and forgets it when ticked', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: const {AppPrefs.keyTimerEnabled: false});
    final row = tester.widget<SetRow>(h.row('working-0'));
    final key = row.sheet.key;
    final container = ProviderScope.containerOf(
      tester.element(h.row('working-0')),
    );
    EnteredValues entered() => container.read(enteredSetsProvider(h.workoutId));

    await tester.showKeyboard(h.fieldOf('working-0', 0));
    tester.testTextInput.enterText('2');
    await tester.pump(const Duration(milliseconds: 300));
    tester.testTextInput.enterText('22');
    await tester.pump(const Duration(milliseconds: 500));
    expect(entered()[key], isNull, reason: 'still typing: "2" never counted');
    await tester.pump(const Duration(milliseconds: 300));
    expect(entered()[key]?[_first]?.weight, 22);

    await tester.showKeyboard(h.fieldOf('working-0', 1));
    tester.testTextInput.enterText('6');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(entered()[key]?[_first]?.reps, 6, reason: 'left: counts at once');

    await h.tap(h.tickOf('working-0'));
    await tester.pump(const Duration(seconds: 1));
    expect(entered()[key]?[_first], isNull, reason: 'logged');
  });
}
