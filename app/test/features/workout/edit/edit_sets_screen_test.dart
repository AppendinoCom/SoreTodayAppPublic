import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import '../workout_harness.dart';

void main() {
  testWidgets('sets are changed mid-workout for today only: what is logged '
      'stays, the program is as it was', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerEnabled: false});
    await h.logSet('working-0', load: '60', count: '8');

    await h.openMenuOf('Bench press', 'Edit sets');
    // The routine editor's controls, without the way sets are measured.
    expect(find.text('Working sets'), findsOneWidget);
    expect(find.text('Measured by'), findsNothing);
    await h.tap(find.text('Add set'));
    await h.tap(find.text('Done'));

    // Asked once where the change goes; today only comes first.
    expect(find.text('Keep this change for'), findsOneWidget);
    expect(
      find.text('Today and later workouts of the program'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Later weeks keep their own planned sets'),
      findsOneWidget,
    );
    await h.tap(find.text('Today only'));

    expect(h.row('working-2'), findsOneWidget);
    final logged = (await h.done('press')).sets.single;
    expect((logged.weight, logged.reps), (60, 8));
    final workout = await h.workout();
    expect(
      Slot.fromJson({
        'id': 's.press',
        'exercise': 'press',
        ...workout.slotPatches['s.press']!,
      }).sets.where((set) => set.type == SetType.working),
      hasLength(3),
    );
    final run = await ProgramRepository(h.db).activeRun();
    expect(run!.changes, isEmpty);
  });

  testWidgets('a change left without an answer is for today', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerEnabled: false});
    await h.openMenuOf('Bench press', 'Edit sets');
    await h.tap(find.text('Myo-reps'));
    await h.tap(find.text('Done'));
    // Swiped away instead of answered.
    await tester.tapAt(const Offset(200, 40));
    await tester.pumpAndSettle();
    expect((await h.workout()).slotPatches.keys, ['s.press']);
    final run = await ProgramRepository(h.db).activeRun();
    expect(run!.changes, isEmpty);
  });

  testWidgets('with effort not tracked the workout shows no RIR, while the '
      'sets are still planned', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: {AppPrefs.keyTimerEnabled: false, AppPrefs.keyTrackEffort: false},
    );
    expect(find.text('RIR'), findsNothing);
    expect(find.textContaining('RIR'), findsNothing);
    expect(find.textContaining('6-8'), findsWidgets);
  });

  testWidgets('with effort tracked the plan asks for RIR', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerEnabled: false});
    expect(find.textContaining('RIR'), findsWidgets);
  });
}
