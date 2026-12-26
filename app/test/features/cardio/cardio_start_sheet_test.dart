import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/cardio/cardio_template.dart';
import 'package:soretoday/domain/cardio/guided_intent.dart';
import 'package:soretoday/domain/cardio/start_choice.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/readiness_answer.dart';
import 'package:soretoday/domain/wellness/readiness_plan.dart';
import 'package:soretoday/features/common/choices/tile_grid.dart';
import 'package:soretoday/features/workout/cardio/cardio_set_row.dart';

import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../workout/workout_harness.dart';
import 'cardio_app.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late FakeRestSignals signals;

  setUp(() {
    db = testDatabase();
    now = trainingNow;
    signals = FakeRestSignals();
  });
  tearDown(() => db.close());

  Future<void> pump(
    WidgetTester tester, {
    Map<String, Object?> settings = const {},
  }) => pumpCardioApp(
    tester,
    db,
    now: () => now,
    signals: signals,
    settings: settings,
  );

  String part(int i) {
    final line = find.byKey(Key('builder_block_$i'));
    return [
      for (final element
          in find.descendant(of: line, matching: find.byType(Text)).evaluate())
        (element.widget as Text).data,
    ].join(' | ');
  }

  Finder templateIs(String name) => find.descendant(
    of: find.byKey(const Key('builder_template')),
    matching: find.text(name),
  );

  Future<void> pickTemplate(WidgetTester tester, String name) async {
    await tapOn(tester, find.byKey(const Key('builder_template')));
    await tapOn(tester, find.text(name).last);
  }

  Future<void> openGuided(WidgetTester tester) async {
    await openCardio(tester);
    await tapOn(tester, find.byKey(const Key('cardio_choose_run')));
    await tapOn(tester, find.text('Build'));
  }

  testWidgets('Just go says what is measured and starts with no goal', (
    tester,
  ) async {
    await pump(tester);
    await openCardio(tester);
    await tapOn(tester, find.byKey(const Key('cardio_choose_run')));
    expect(find.byKey(const Key('cardio_start_sheet')), findsOneWidget);
    expect(
      find.text(
        'Starts now. The app only measures your time, distance and heart '
        'rate.',
      ),
      findsOneWidget,
    );
    await tapOn(tester, find.byKey(const Key('cardio_goal_start')));
    expect(find.text('No goal: end when you like'), findsOneWidget);
    final workout = await db.select(db.workouts).getSingle();
    expect(workout.name, 'Run outside');
    await closeApp(tester);
  });

  testWidgets('the title stays in view at large text, scrolled to Start', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(tester);
    await openGuided(tester);
    final title = find.descendant(
      of: find.byKey(const Key('cardio_start_title')),
      matching: find.text('Run outside'),
    );
    // Not part of what scrolls.
    expect(
      find.descendant(
        of: find.byKey(const Key('cardio_start_sheet')),
        matching: title,
      ),
      findsNothing,
    );
    await tester.drag(
      find.byKey(const Key('cardio_start_sheet')),
      const Offset(0, -2000),
    );
    await tester.pumpAndSettle();
    final sheet = tester.getRect(find.byType(BottomSheet));
    final shown = tester.getRect(title);
    expect(shown.top, greaterThanOrEqualTo(sheet.top));
    expect(
      tester.getRect(find.byKey(const Key('cardio_start_sheet'))).top,
      greaterThanOrEqualTo(shown.bottom),
    );
    await closeApp(tester);
  });

  testWidgets('the activities are the shared tile grid', (tester) async {
    await pump(tester);
    await openCardio(tester);
    final tiles = find.byKey(const Key('cardio_activity_tiles'));
    expect(
      find.descendant(
        of: tiles,
        matching: find.byType(TileGrid<CardioModality>),
      ),
      findsWidgets,
    );
    expect(
      find.descendant(
        of: find.byType(TileGrid<CardioModality>),
        matching: find.byKey(const Key('cardio_choose_run')),
      ),
      findsOneWidget,
    );
    await closeApp(tester);
  });

  testWidgets('Set a goal takes a typed distance', (tester) async {
    await pump(tester);
    await openCardio(tester);
    await tapOn(tester, find.byKey(const Key('cardio_choose_run')));
    await tapOn(tester, find.text('Set a goal'));
    expect(
      find.text('Shows what is left. No pace or zone to keep.'),
      findsOneWidget,
    );
    await tapOn(tester, find.text('Distance'));
    await tester.enterText(find.byKey(const Key('cardio_goal_field')), '7');
    await tapOn(tester, find.byKey(const Key('cardio_goal_start')));
    final workout = await db.select(db.workouts).getSingle();
    expect(workout.name, 'Run outside · 7 km');
    await closeApp(tester);
  });

  Future<List<Map<String, Object?>>> startedSets() async {
    final workout = await db.select(db.workouts).getSingle();
    final plan = jsonDecode(workout.plan!) as Map<String, Object?>;
    final slot = (plan['slots']! as List).single as Map<String, Object?>;
    return [
      ...(slot['warmups'] as List? ?? const []),
      ...(slot['sets']! as List),
    ].cast<Map<String, Object?>>();
  }

  testWidgets('Build opens on Fat burn: warm-up, steady and cool-down over '
      '30 min, starts and is remembered', (tester) async {
    await pump(tester);
    await openGuided(tester);
    expect(part(0), 'Warm-up | 5:00 · Zones 1–2');
    expect(part(1), 'Steady | 22:00 · Zone 2');
    expect(part(2), 'Cool-down | 3:00 · Zones 1–2');
    expect(find.text('Total 30:00'), findsOneWidget);
    expect(find.byKey(const Key('builder_shape')), findsOneWidget);

    await tapOn(tester, find.byKey(const Key('cardio_goal_start')));
    final workout = await db.select(db.workouts).getSingle();
    expect(workout.name, 'Fat burn · 30 min');
    final sets = await startedSets();
    expect([for (final s in sets) s['seconds']], [300, 1320, 180]);
    expect((sets[1]['cardio']! as Map)['guide'], 'fatBurn');

    final stored = await SettingsRepository(db).all();
    final choice = LastStartChoices.fromJson(stored[LastStartChoices.key])
        .choices
        .values
        .single;
    expect(choice.way, StartWay.guided);
    expect(choice.template, CardioTemplate.fatBurn);
    expect(choice.blocks, hasLength(3));
    expect(choice.minutes, 30);
    await closeApp(tester);
  });

  testWidgets('the owner\'s session: 30 min zone 2, then 7 × 0:30 / 0:30 '
      'in a few taps', (tester) async {
    await pump(tester);
    await openGuided(tester);
    await tapOn(tester, find.byKey(const Key('builder_block_1')));
    await tapOn(tester, find.byKey(const Key('block_time_value')));
    await tapOn(tester, find.text('30:00'));
    await tapOn(tester, find.byKey(const Key('block_done')));
    expect(part(1), 'Steady | 30:00 · Zone 2');

    await tapOn(tester, find.byKey(const Key('builder_add')));
    await tapOn(tester, find.byKey(const Key('builder_add_interval')));
    await tapOn(tester, find.byKey(const Key('rounds_less')));
    expect(find.text('7'), findsOneWidget);
    await tapOn(tester, find.byKey(const Key('block_done')));
    // Added before the cool-down.
    expect(part(2), 'Interval set | 7 × 0:30 / 0:30 · Zones 4–5');
    expect(part(3), 'Cool-down | 3:00 · Zones 1–2');
    expect(find.text('Total 44:30'), findsOneWidget);
    // Fat burn only prefilled it: edited, it is the lifter's own session.
    expect(templateIs('Custom'), findsOneWidget);

    await tapOn(tester, find.byKey(const Key('cardio_goal_start')));
    final sets = await startedSets();
    expect(sets.length, 1 + 1 + 13 + 1);
    expect((await db.select(db.workouts).getSingle()).name, 'Custom · 45 min');
    final marked = sets.where((s) => (s['cardio']! as Map)['block'] == 1);
    expect(marked.length, 13);
    expect({for (final s in marked) s['seconds']}, {30});

    // The live view opens by itself; the workout under it has no set rows
    // to type into while the session runs.
    expect(find.byKey(const Key('live_start')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cardio_timer_toggle')), findsOneWidget);
    expect(find.byType(CardioSetRow), findsNothing);
    await closeApp(tester);
  });

  testWidgets('an interval set is edited in place: work, rest, rounds and a '
      'rest after the last', (tester) async {
    await pump(tester);
    await openGuided(tester);
    await pickTemplate(tester, 'HIIT');
    expect(part(1), 'Interval set | 10 × 0:20 / 0:40 · Zone 5');
    await tapOn(tester, find.byKey(const Key('builder_block_1')));
    await tapOn(tester, find.byKey(const Key('work_time_more')));
    await tapOn(tester, find.byKey(const Key('rest_time_value')));
    await tapOn(tester, find.text('0:15'));
    await tapOn(tester, find.byKey(const Key('work_zone')));
    await tapOn(tester, find.text('Zones 4–5'));
    await tapOn(tester, find.byKey(const Key('rest_after_last')));
    expect(
      find.text('10 × 0:25 / 0:15 · Zones 4–5'),
      findsNWidgets(2), // the sheet's line and the row behind it
    );
    await tapOn(tester, find.byKey(const Key('block_done')));
    // 5:00 warm-up + 10 × (0:25 + 0:15) + 3:00 cool-down.
    expect(find.text('Total 14:40'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a removed block comes back with Undo', (tester) async {
    await pump(tester);
    await openGuided(tester);
    await tapOn(tester, find.byKey(const Key('builder_block_2')));
    await tapOn(tester, find.byKey(const Key('block_remove')));
    expect(find.byKey(const Key('builder_block_2')), findsNothing);
    expect(find.text('Total 27:00'), findsOneWidget);
    await tapOn(tester, find.text('Undo'));
    expect(part(2), 'Cool-down | 3:00 · Zones 1–2');
    await closeApp(tester);
  });

  group('on a day answered Go lighter for Readiness', () {
    Map<String, Object?> lighterDay({ReadinessChoice? choice}) => {
      WellnessPrefs.keyEnabled: true,
      LastStartChoices.key: const LastStartChoices({
        CardioModality.outdoorRun: StartChoice(
          way: StartWay.guided,
          intent: GuidedIntent.intervals,
          minutes: 40,
        ),
      }).toJson(),
      if (choice != null)
        ReadinessAnswers.settingsKeyOf(
          CalendarDay.of(trainingNow),
        ): ReadinessAnswer(
          level: ReadinessLevel.lighter,
          choice: choice,
        ).toJson(),
    };

    testWidgets('the builder opens on Fat burn and 75 % of the last minutes; '
        'Intervals stays a tap away', (tester) async {
      await pump(tester, settings: lighterDay(choice: ReadinessChoice.lighter));
      await openCardio(tester);
      await tapOn(tester, find.byKey(const Key('cardio_choose_run')));
      expect(find.text('Total 30:00'), findsOneWidget);
      expect(find.byKey(const Key('builder_note')), findsOneWidget);
      expect(templateIs('Fat burn'), findsOneWidget);

      // Only a preselection: Intervals can still be picked and started.
      await pickTemplate(tester, 'Intervals');
      await tapOn(tester, find.byKey(const Key('cardio_goal_start')));
      final workout = await db.select(db.workouts).getSingle();
      expect(workout.name, 'Intervals · 40 min');
      await closeApp(tester);
    });

    testWidgets('as planned: the last pick as it was, no note', (tester) async {
      await pump(
        tester,
        settings: lighterDay(choice: ReadinessChoice.asPlanned),
      );
      await openCardio(tester);
      await tapOn(tester, find.byKey(const Key('cardio_choose_run')));
      expect(find.text('Total 40:00'), findsOneWidget);
      expect(find.byKey(const Key('builder_note')), findsNothing);
      expect(templateIs('Intervals'), findsOneWidget);
      await closeApp(tester);
    });
  });
}
