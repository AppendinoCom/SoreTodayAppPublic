import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/rest/rest_alerts_offer.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/common/formatting.dart';
import 'package:soretoday/features/workout/set_row.dart';

import 'workout_harness.dart';

void main() {
  testWidgets('the exercise that is up is open; the others are a line each', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open();

    expect(find.text('Upper'), findsOneWidget);
    expect(find.text('0 of 11 sets'), findsOneWidget);
    for (final name in ['Bench press', 'Cable fly', 'Curl', 'Plank']) {
      expect(find.text(name), findsOneWidget);
    }
    // Only Bench press shows its rows: a warm-up and two working sets.
    expect(h.rowLabels, ['W1', '1', '2']);
    expect(find.text('Elbows tucked.'), findsOneWidget);
    expect(find.text('0/2'), findsNWidgets(3));

    // A tap on another header opens that card and closes this one.
    await h.tap(find.text('Cable fly'));
    expect(h.rowLabels, ['1', 'D1', 'M1', 'SH']);
    expect(find.text('Elbows tucked.'), findsNothing);

    // A tap on the open header closes it.
    await h.tap(
      find.descendant(of: h.card('Cable fly'), matching: find.text('0/4')),
    );
    expect(find.byType(SetRow), findsNothing);
  });

  testWidgets('warm-ups alone are named in the header, not "0 of 11"', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerEnabled: false});

    await h.logSet('warmup-0', load: '40', count: '8');
    expect(find.text('0 of 11 sets · 1 warm-up'), findsOneWidget);
    await h.logSet('working-0', load: '80', count: '8');
    expect(find.text('1 of 11 sets'), findsOneWidget);
  });

  testWidgets('finishing an exercise moves on to the next one', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerEnabled: false});

    await h.logSet('working-0', load: '80', count: '8');
    expect(h.rowLabels, ['W1', '1', '2']);
    expect(find.text('1 of 11 sets'), findsOneWidget);
    await h.logSet('working-1', load: '75', count: '9');

    // Bench press is done (its warm-up does not count); Cable fly is up.
    expect(h.rowLabels, ['1', 'D1', 'M1', 'SH']);
    expect(find.text('2/2'), findsOneWidget);
    final press = await h.done('press');
    expect(press.slotId, 's.press');
    expect(
      [for (final set in press.sets) (set.type, set.weight, set.reps)],
      [(SetType.working, 80, 8), (SetType.working, 75, 9)],
    );
  });

  testWidgets('set extensions carry the load over and log what they are', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerEnabled: false});
    await h.tap(find.text('Cable fly'));

    // The technique heads its sets and is a badge on the header.
    expect(find.text('DROP SET'), findsNWidgets(2));
    expect(find.text('-25% weight'), findsOneWidget);
    expect(find.text(unbroken('30 s hold, stretched')), findsOneWidget);

    await h.logSet('working-0', load: '40', count: '12');
    // A tick on the empty drop set takes 40 kg less a quarter.
    await h.logSet('drop-0', count: '8');
    // The hold is logged by its seconds; the plan's 30 s when none typed.
    await h.logSet('hold-0');

    final fly = await h.done('fly');
    final sets = {for (final set in fly.sets) (set.type, set.index): set};
    expect(sets[(SetType.drop, 0)]!.weight, 30);
    expect(sets[(SetType.drop, 0)]!.reps, 8);
    final hold = sets[(SetType.hold, 0)]!;
    expect((hold.seconds, hold.reps), (30, null));
  });

  testWidgets('myo-reps grow by a set where the plan allows it', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerEnabled: false});
    await h.tap(find.text('Cable fly'));
    expect(find.byTooltip('Remove set'), findsNothing);

    await h.tap(find.byTooltip('Add set'));
    expect(h.rowLabels, ['1', 'D1', 'M1', 'M2', 'SH']);
    expect(find.text('0/5'), findsOneWidget);
    await h.logSet('myoRep-1', load: '30', count: '4');
    expect((await h.done('fly')).sets.single.reps, 4);

    // Taking the added set away takes what was logged in it along.
    await h.tap(find.byTooltip('Remove set'));
    expect(h.rowLabels, ['1', 'D1', 'M1', 'SH']);
    expect(find.byTooltip('Remove set'), findsNothing);
    final fly = (await h.workout()).exercises.where(
      (e) => e.exerciseId == 'fly',
    );
    expect(fly.expand((exercise) => exercise.sets), isEmpty);
  });

  testWidgets('a superset is done in turns', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open();
    await h.tap(find.text('Curl'));
    expect(find.text('SUPERSET · REST 1 MIN AFTER THE ROUND'), findsOneWidget);
    expect(find.text('SS 1/2'), findsOneWidget);
    expect(find.text('SS 2/2'), findsOneWidget);

    // After Curl's set comes Pushdown's, without a rest.
    await h.logSet('working-0', load: '15', count: '10');
    expect(find.text('Take set back'), findsNothing);
    expect(find.text('SUPERSET REST · PUSHDOWN'), findsNothing);
    expect(
      find.descendant(of: h.card('Pushdown'), matching: find.byType(SetRow)),
      findsNWidgets(2),
    );

    // After the round the superset rests, and Curl is open again right
    // away for the next round: Pushdown's second set does not stay up.
    await h.logSet('working-0', load: '20', count: '12');
    expect(find.text('SUPERSET REST · PUSHDOWN'), findsOneWidget);
    expect(find.text('1:00'), findsOneWidget);
    expect(
      find.descendant(of: h.card('Curl'), matching: find.byType(SetRow)),
      findsNWidgets(2),
    );
    expect(
      find.descendant(of: h.card('Pushdown'), matching: find.byType(SetRow)),
      findsNothing,
    );
    await h.wait(61);
    expect(find.text('1:00'), findsNothing);
    expect(
      find.descendant(of: h.card('Curl'), matching: find.byType(SetRow)),
      findsNWidgets(2),
    );
  });

  testWidgets('an exercise logged by time has no reps', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerEnabled: false});
    await h.tap(find.text('Plank'));
    // Only the seconds: no reps, and the plan aims for no RIR.
    expect(
      find.descendant(of: h.row('working-0'), matching: find.byType(TextField)),
      findsOneWidget,
    );
    expect(find.text('REPS'), findsNothing);
    await h.logSet('working-0', load: '45');
    final plank = (await h.done('plank')).sets.single;
    expect((plank.weight, plank.reps), (45, null));
  });

  testWidgets('weights are typed in pounds and stored in kilograms', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: {AppPrefs.keyWeightUnit: 'lb', AppPrefs.keyTimerEnabled: false},
    );
    expect(find.text('LB'), findsOneWidget);
    await h.logSet('working-0', load: '220', count: '5');
    final set = (await h.done('press')).sets.single;
    expect(set.weight, closeTo(99.79, 0.01));
  });

  testWidgets('working sets can be added once the settings allow it', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyAllowExtraSets: true});
    await h.tap(find.byTooltip('Add set'));
    expect(h.rowLabels, ['W1', '1', '2', '3']);
    expect(find.text('0/3'), findsOneWidget);
    expect((await h.done('press')).extraSets, {SetType.working: 1});
    await h.tap(find.byTooltip('Remove set'));
    expect(h.rowLabels, ['W1', '1', '2']);
  });

  testWidgets('without that setting the plan decides', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open();
    expect(find.byTooltip('Add set'), findsNothing);
  });

  testWidgets('finishing shows what the workout came to', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerEnabled: false});
    await h.logSet('working-0', load: '80', count: '8');
    h.now = h.now.add(const Duration(minutes: 47));

    await h.tap(find.text('Finish workout'));
    expect(find.text('Summary'), findsWidgets);
    expect(find.text('47 min'), findsWidgets);
    expect(find.text('640 kg'), findsOneWidget);
    await h.tap(find.text('Done'));

    // Back where the workout was opened from, and it is finished.
    expect(find.text('open'), findsOneWidget);
    expect((await h.workout()).completedAt, h.now);

    // Looked at again it is read-only until it is reopened.
    await h.tap(find.text('open'));
    expect(find.text('Workout finished'), findsOneWidget);
    expect(find.byType(SetRow), findsNothing);
    await h.tap(find.text('Bench press'));
    expect(tester.widget<SetRow>(h.row('working-0')).isReadOnly, isTrue);
    expect(find.byTooltip('Exercise actions'), findsNothing);

    await h.tap(find.text('Reopen'));
    expect(find.text('Finish workout'), findsOneWidget);
    expect((await h.workout()).completedAt, isNull);
  });

  testWidgets('rest alerts are offered once the workout is over, never while '
      'sets are logged', (tester) async {
    final h = WorkoutHarness(tester);
    h.permission.granted = false;
    await h.open();
    // The set starts the rest timer: no question over the workout.
    await h.logSet('working-0', load: '80', count: '8');
    expect(find.byKey(const ValueKey('rest_alerts_offer')), findsNothing);
    expect(h.permission.requests, 0);

    await h.tap(find.text('Finish workout'));
    await h.tap(find.text('Done'));
    expect(find.text('Rest timer alerts'), findsOneWidget);
    await h.tap(find.text('Turn on'));
    expect(h.permission.requests, 1);
    expect((await SettingsRepository(h.db).all())[restAlertsAskedKey], isTrue);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a workout left is picked up where it was', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerEnabled: false});
    await h.logSet('working-0', load: '80', count: '8');
    await h.logSet('working-1', load: '80', count: '8');
    await h.tap(find.byType(BackButton));
    await h.tap(find.text('Keep workout running'));
    expect(find.text('open'), findsOneWidget);

    await h.tap(find.text('open'));
    expect(h.rowLabels, ['1', 'D1', 'M1', 'SH']);
    expect(find.text('2 of 11 sets'), findsOneWidget);
  });

  testWidgets('the whole workout can be started over', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerEnabled: false});
    await h.logSet('working-0', load: '80', count: '8');
    await h.openMenuOf('Cable fly', 'Skip');

    await h.tap(find.byTooltip('Workout actions'));
    await h.tap(find.text('Reset workout'));
    expect(find.text('Start this workout over?'), findsOneWidget);
    await h.tap(find.text('Cancel'));
    expect((await h.workout()).exercises, hasLength(2));

    await h.tap(find.byTooltip('Workout actions'));
    await h.tap(find.text('Reset workout'));
    await h.tap(find.text('Reset workout').last);
    expect((await h.workout()).exercises, isEmpty);
    expect(find.text('0 of 11 sets'), findsOneWidget);
    expect(h.rowLabels, ['W1', '1', '2']);
    expect(
      tester.widget<TextField>(h.fieldOf('working-0', 0)).controller!.text,
      '',
    );
  });

  testWidgets('RIR is asked only where the plan aims for one', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerEnabled: false});
    Finder fields(String rowId) =>
        find.descendant(of: h.row(rowId), matching: find.byType(TextField));

    // Bench press has RIR targets: a column, but no field on the warm-up.
    expect(find.text('RIR'), findsOneWidget);
    expect(fields('warmup-0'), findsNWidgets(2));
    expect(fields('working-0'), findsNWidgets(3));
    await h.logSet('warmup-0', load: '40', count: '10');
    expect((await h.done('press')).sets.single.rir, isNull);
    final narrow = tester.getSize(h.fieldOf('working-0', 0)).width;

    // Cable fly has none: no column, and the other fields take its room.
    await h.tap(find.text('Cable fly'));
    expect(find.text('RIR'), findsNothing);
    for (final row in ['working-0', 'drop-0', 'myoRep-0', 'hold-0']) {
      expect(fields(row), findsNWidgets(2), reason: row);
    }
    expect(
      tester.getSize(h.fieldOf('working-0', 0)).width,
      greaterThan(narrow),
    );
  });

  testWidgets('a set keeps the RIR it once had where none is asked', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    LoggedSet old(SetType type) => LoggedSet(
      type: type,
      index: 0,
      loggedAt: WorkoutHarness.start,
      weight: 20,
      reps: 12,
      rir: 2,
    );
    await h.open(
      prefs: {AppPrefs.keyTimerEnabled: false},
      seed: (workoutId) async {
        await h.workouts.logSet(
          workoutId,
          exerciseId: 'press',
          slotId: 's.press',
          set: old(SetType.warmup),
        );
        await h.workouts.logSet(
          workoutId,
          exerciseId: 'fly',
          slotId: 's.fly',
          set: old(SetType.working),
        );
      },
    );

    // Logged sets are folded to a line; a tap opens their fields.
    await h.expand('warmup-0');
    await tester.enterText(h.fieldOf('warmup-0', 1), '10');
    await tester.pumpAndSettle();
    final warmup = (await h.done('press')).sets.single;
    expect((warmup.reps, warmup.rir), (10, 2));

    await h.tap(find.text('Cable fly'));
    await h.expand('working-0');
    await tester.enterText(h.fieldOf('working-0', 1), '11');
    await tester.pumpAndSettle();
    final working = (await h.done('fly')).sets.single;
    expect((working.reps, working.rir), (11, 2));
  });

  testWidgets('the screen lays out in the dark theme', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(brightness: Brightness.dark);
    expect(find.text('0 of 11 sets'), findsOneWidget);
    expect(find.text('Finish workout'), findsOneWidget);
    await h.logSet('working-0', load: '80', count: '8');
    expect(find.text('REST · BENCH PRESS'), findsOneWidget);
    expect(find.text('Skip'), findsWidgets);
  });
}
