import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/cardio/cardio_block.dart';
import 'package:soretoday/domain/cardio/cardio_plan.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_template.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/common/formatting.dart';
import 'package:soretoday/features/workout/cardio/cardio_set_row.dart';
import 'package:soretoday/features/workout/workout_screen.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

import '../../../support/test_database.dart';
import '../../../support/under_bars.dart';

/// A lifter's session: warm-up, 30:00 zone 2, 7 × 0:30 / 0:30, cool-down.
final _sets = plannedSetsOf(
  segmentsOfBlocks([
    newStepBlock(SegmentKind.warmup),
    StepBlock(
      CardioSegment(
        seconds: 1800,
        target: zoneTarget(SegmentKind.steady, 2, 2),
      ),
    ),
    newIntervalBlock().copyWith(rounds: 7),
    newStepBlock(SegmentKind.cooldown),
  ]),
);

void main() {
  late AppDatabase db;
  final now = DateTime.utc(2026, 12, 21, 7);

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  /// A lifter's session with its warm-up and steady part run, [finished]
  /// or still going, open on the workout screen.
  Future<String> open(
    WidgetTester tester, {
    bool finished = false,
    Size size = const Size(1206, 2622),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await ExerciseRepository(db).saveAll(const [
      Exercise(
        id: 'tm',
        name: 'Treadmill Run',
        primaryMuscles: ['Cardio'],
        libraryId: 'cardio-treadmill',
        inputMode: SetInputMode.distance,
        source: ExerciseSource.library,
      ),
    ]);
    await SettingsRepository(db).put(AppPrefs.keyTimerEnabled, false);
    final repository = WorkoutRepository(db);
    final workout = await repository.start(
      plan: Routine(
        id: 'r',
        name: 'Custom · 45 min',
        slots: [
          Slot(
            id: 's.tm',
            exerciseId: 'tm',
            inputMode: SetInputMode.distance,
            sets: _sets,
          ),
        ],
      ),
      at: now,
    );
    for (final (type, index, seconds) in [
      (SetType.warmup, 0, 300),
      (SetType.working, 0, 1800),
    ]) {
      await repository.logSet(
        workout.id,
        exerciseId: 'tm',
        slotId: 's.tm',
        set: LoggedSet(
          type: type,
          index: index,
          loggedAt: now,
          seconds: seconds,
          meters: seconds * 3,
        ),
      );
    }
    if (finished) {
      await repository.setCompleted(
        workout.id,
        now.add(const Duration(minutes: 40)),
      );
    }
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: TextButton(
              onPressed: () => context.push(workoutRoute(workout.id)),
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(
          path: '/workout/:id',
          builder: (context, state) =>
              WorkoutScreen(workoutId: state.pathParameters['id']!),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => now),
        ],
        child: MaterialApp.router(
          theme: appTheme(Brightness.light),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return workout.id;
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 4));
  }

  String text(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data!;

  // Reported: the card read "15 sets · 30:00" and the header
  // "2 of 15 sets" for a 44:30 session built from four blocks.
  testWidgets('a built session reads by its blocks and planned total', (
    tester,
  ) async {
    await open(tester);
    expect(
      find.text(
        unbroken(
          'Warm-up · 30:00 zone 2 · 7 × 0:30 / 0:30 · Cool-down · 46:30',
        ),
      ),
      findsOneWidget,
    );
    expect(text(tester, const Key('exercise_card_blocks')), '2/4 blocks');
    expect(text(tester, const Key('workout_progress_line')), '2 of 4 blocks');
    // The workout's time as a clock, never "0 min".
    expect(text(tester, const Key('workout_clock')), '0:00');
    expect(find.text('0 min'), findsNothing);
    expect(find.textContaining('sets'), findsNothing);
    await close(tester);
  });

  // "Rest 1:30" and "Skip exercise" under a session with its own rests:
  // a started session is ended, its blocks not run stay as they are.
  testWidgets('a started session is ended, not rested or skipped', (
    tester,
  ) async {
    await open(tester);
    expect(find.textContaining('Rest 1:30'), findsNothing);
    expect(find.text('Skip exercise'), findsNothing);
    final end = find.byKey(const Key('cardio_session_end'));
    expect(
      find.descendant(of: end, matching: find.text('End session')),
      findsOneWidget,
    );
    await revealClear(tester, end);
    await tester.tap(end);
    await tester.pumpAndSettle();
    final exercise = await db.select(db.workoutExercises).getSingle();
    expect(exercise.completedAt, isNotNull);
    expect(exercise.skipped, isFalse);
    await close(tester);
  });

  testWidgets('after the session its phases are corrected as phases', (
    tester,
  ) async {
    await open(tester, finished: true);
    await tester.tap(find.text('Treadmill Run'));
    await tester.pumpAndSettle();
    expect(find.byType(CardioSetRow), findsNothing);
    // Header, summary and history: one time, 40 minutes as 40:00.
    expect(text(tester, const Key('workout_clock')), '40:00');
    final steady = find.byKey(const ValueKey('cardio_phase_1'));
    await revealClear(tester, steady);
    expect(
      find.descendant(of: steady, matching: find.text('Steady')),
      findsOneWidget,
    );
    // The seven rounds fold to one row until it is opened.
    expect(find.byKey(const ValueKey('cardio_phase_4')), findsNothing);
    final fold = find.byKey(const ValueKey('cardio_phase_set_2'));
    expect(
      find.descendant(
        of: fold,
        matching: find.text('Intervals · 0 of 7 rounds'),
      ),
      findsOneWidget,
    );
    await revealClear(tester, fold);
    await tester.tap(fold);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('cardio_phase_4')),
        matching: find.text('Work 2/7'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('cardio_phase_4')),
        matching: find.text('Not run'),
      ),
      findsOneWidget,
    );
    // A session has its own rests; finished, nothing is left to skip.
    expect(find.textContaining('Rest 1:30'), findsNothing);
    expect(find.text('Skip exercise'), findsNothing);
    expect(find.byKey(const Key('cardio_session_end')), findsNothing);
    // A finished workout is changed under Edit.
    await tester.ensureVisible(find.byKey(const Key('workout_edit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('workout_edit')));
    await tester.pumpAndSettle();
    await revealClear(tester, steady);
    await tester.tap(steady);
    await tester.pumpAndSettle();
    expect(find.text('Steady · planned 30:00'), findsOneWidget);
    expect(find.byKey(const Key('phase_heart')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('phase_time')), '28:15');
    await tester.enterText(find.byKey(const Key('phase_heart')), '138');
    await tester.tap(find.byKey(const Key('phase_save')));
    await tester.pumpAndSettle();
    final sets = await db.select(db.loggedSets).get();
    final steadySet = sets.singleWhere((s) => s.type == SetType.working);
    expect(steadySet.seconds, 28 * 60 + 15);
    expect(steadySet.cardio, contains('138'));
    expect(steadySet.rir, isNull);
    expect(
      find.descendant(of: steady, matching: find.textContaining('138 bpm')),
      findsOneWidget,
    );
    await close(tester);
  });

  // "Workout fini…" next to Summary, Edit and Reopen: the title keeps its
  // words, and the buttons move under it when they do not fit beside it.
  testWidgets('the finished banner fits a small phone', (tester) async {
    await open(tester, finished: true, size: const Size(1125, 2001));
    final title = find.byKey(const Key('workout_finished_title'));
    expect(tester.widget<Text>(title).data, 'Workout finished');
    expect(tester.widget<Text>(title).overflow, isNull);
    final reopen = tester.getRect(find.text('Reopen'));
    expect(reopen.top, greaterThan(tester.getRect(title).bottom));
    await close(tester);
  });
}
