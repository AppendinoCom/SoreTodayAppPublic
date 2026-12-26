import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import 'workout_harness.dart';

/// *Swap* in the middle of an exercise: the new one is asked only for the
/// sets still to do.
void main() {
  const noTimer = {AppPrefs.keyTimerEnabled: false};

  Future<void> swap(
    WorkoutHarness h, {
    required String from,
    required String to,
    bool fromNowOn = false,
  }) async {
    await h.openMenuOf(from, 'Swap');
    await h.tap(find.text(to).last);
    if (fromNowOn) await h.tap(find.text('From now on'));
    await h.tap(find.widgetWithText(FilledButton, 'Swap'));
  }

  testWidgets('for this workout', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: noTimer);
    await h.logSet('warmup-0', load: '40', count: '8');
    await h.logSet('working-0', load: '80', count: '8');
    await swap(h, from: 'Bench press', to: 'Dip');

    expect(h.rowLabels, ['1']);
    expect((await h.done('dip')).removedSets, {
      SetType.warmup: [0],
      SetType.working: [0],
    });
    // What was done before the swap stays as it was logged.
    expect((await h.done('press')).sets, hasLength(2));

    // The way back asks for no more either, and keeps its own sets.
    await swap(h, from: 'Dip', to: 'Bench press');
    expect(h.card('Dip'), findsNothing);
    final press = await h.done('press');
    expect(press.sets, hasLength(2));
    expect(press.removedSets, isEmpty);
  });

  testWidgets('from now on, with the plan of later days left whole', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: noTimer);
    await h.logSet('working-0', load: '80', count: '8');
    await swap(h, from: 'Bench press', to: 'Dip', fromNowOn: true);

    expect(h.rowLabels, ['W1', '1']);
    final run = (await ProgramRepository(h.db).activeRun())!;
    expect(run.changes.single.patch, {'exercise': 'dip', 'note': null});
  });

  testWidgets('of a finished exercise asks for all of it once more', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: noTimer);
    await h.logSet('working-0', load: '80', count: '8');
    await h.logSet('working-1', load: '80', count: '7');
    await swap(h, from: 'Bench press', to: 'Dip');

    expect(h.rowLabels, ['W1', '1', '2']);
    expect((await h.done('dip')).removedSets, isEmpty);
  });

  testWidgets('in a workout of its own plan', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: noTimer, free: ['press', 'plank']);
    final all = h.rowLabels.length;
    await h.logSet('working-0', load: '12', count: '10');
    await swap(h, from: 'Bench press', to: 'Dip');

    expect(h.rowLabels, hasLength(all - 1));
    expect((await h.done('press')).sets, hasLength(1));
  });
}
