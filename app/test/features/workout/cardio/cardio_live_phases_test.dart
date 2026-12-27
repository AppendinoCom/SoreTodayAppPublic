import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/heart_rate/strap_link.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/watch/watch_channel.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_plan.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/cardio/guided_session.dart';
import 'package:soretoday/domain/cardio/phase_haptics.dart';
import 'package:soretoday/domain/free_workout/free_plan.dart';
import 'package:soretoday/domain/heart_rate/heart_rate_measurement.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/rest/rest_timer.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/watch/watch_live.dart';
import 'package:soretoday/features/heart_rate/strap_provider.dart';
import 'package:soretoday/features/workout/cardio/cardio_live_page.dart';
import 'package:soretoday/features/workout/cardio/phase_signals.dart';
import 'package:soretoday/features/workout/rest/rest_signals.dart';
import 'package:soretoday/features/workout/watch/watch_state_provider.dart';
import 'package:soretoday/features/workout/workout_screen.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

import '../../../support/test_database.dart';
import '../../../support/under_bars.dart';
import '../workout_harness.dart';

class _Haptics implements PhaseHaptics {
  final played = <List<HapticPulse>>[];

  @override
  Future<void> play(List<HapticPulse> pattern) async => played.add(pattern);
}

/// A watch that says what the test says.
class _Watch extends WatchChannel {
  _Watch() : super(isSupported: false);

  final readings = StreamController<WatchLive>.broadcast();

  @override
  Stream<WatchLive> get live => readings.stream;
}

class _Strap implements StrapLink {
  final events = StreamController<StrapEvent>.broadcast();

  @override
  Stream<StrapEvent> connect(String id) => events.stream;

  @override
  Stream<List<StrapFound>> scan({
    Duration time = const Duration(seconds: 15),
  }) => const Stream.empty();
}

CardioSegment _seg(SegmentKind kind, int seconds) => CardioSegment(
  seconds: seconds,
  // Hard work: not a run/walk, whose parts are called run and walk.
  target: CardioTarget(kind: kind, effort: kind == SegmentKind.work ? 8 : 4),
);

void main() {
  late AppDatabase db;
  late DateTime now;
  late FakeRestSignals signals;
  late _Haptics haptics;

  setUp(() {
    db = testDatabase();
    now = DateTime.utc(2026, 12, 12, 18);
    signals = FakeRestSignals();
    haptics = _Haptics();
  });
  tearDown(() => db.close());

  /// A workout of [slots] open on its screen.
  Future<String> open(
    WidgetTester tester,
    List<Slot> slots, {
    Map<String, Object?> prefs = const {},
    List<Override> overrides = const [],
  }) async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await ExerciseRepository(db).saveAll(const [
      Exercise(id: 'press', name: 'Bench press', primaryMuscles: ['Chest']),
      Exercise(
        id: 'tm',
        name: 'Treadmill Run',
        primaryMuscles: ['Cardio'],
        libraryId: 'cardio-treadmill',
        inputMode: SetInputMode.distance,
        source: ExerciseSource.library,
      ),
    ]);
    final settings = SettingsRepository(db);
    await settings.put(AppPrefs.keyTimerEnabled, false);
    for (final MapEntry(:key, :value) in prefs.entries) {
      await settings.put(key, value);
    }
    final workout = await WorkoutRepository(db).start(
      plan: Routine(id: 'r', name: 'Day 4', slots: slots),
      at: now,
    );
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
          ...overrides,
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => now),
          restSignalsProvider.overrideWithValue(signals),
          phaseHapticsProvider.overrideWithValue(haptics),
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

  Future<void> tick(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds; i++) {
      now = now.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 4));
  }

  testWidgets('a treadmill run added to a lifting workout opens full screen '
      'and its time is logged on its set in the same workout', (tester) async {
    final id = await open(tester, [
      addedSlot(id: 's.press', exerciseId: 'press'),
      addedSlot(id: 's.tm', exerciseId: 'tm', inputMode: SetInputMode.distance),
    ]);
    // The lifting is the card open; the run is opened by its name.
    await revealClear(tester, find.text('Treadmill Run'));
    await tester.tap(find.text('Treadmill Run'));
    await tester.pumpAndSettle();
    final entry = find.byKey(const Key('cardio_full_screen'));
    await revealClear(tester, entry);
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(find.byType(CardioLivePage), findsOneWidget);
    expect(find.text('Treadmill Run'), findsOneWidget);
    // One phase: the heart and the distance, no phase card.
    expect(find.byKey(const Key('live_now_page')), findsNothing);
    expect(find.byKey(const Key('live_phase_block')), findsNothing);

    await tester.tap(find.byKey(const Key('live_start')));
    await tick(tester, 125);
    await tester.tap(find.byKey(const Key('live_finish')));
    await tester.pumpAndSettle();
    expect(find.byType(CardioLivePage), findsNothing);
    await tick(tester, 2);
    await tester.pumpAndSettle();

    final sets = await db.select(db.loggedSets).get();
    final exercise = await (db.select(
      db.workoutExercises,
    )..where((e) => e.id.equals(sets.single.workoutExerciseId))).getSingle();
    expect(exercise.exerciseId, 'tm');
    expect(sets.single.seconds, 125);
    expect(await db.select(db.workouts).get(), hasLength(1));
    expect((await db.select(db.workouts).getSingle()).id, id);
    await close(tester);
  });

  testWidgets('a session of phases shows the phase and the heart rate '
      'together, counts down without hiding the heart rate, signals the '
      'change and shows the banner; the timeline knows where it is', (
    tester,
  ) async {
    await open(tester, [
      cardioSlot(
        CardioSession(
          type: CardioSessionType.intervals,
          modality: CardioModality.treadmill,
          segments: [
            _seg(SegmentKind.warmup, 10),
            _seg(SegmentKind.work, 60),
            _seg(SegmentKind.cooldown, 30),
          ],
        ),
        id: 's.tm',
        exerciseId: 'tm',
      ),
    ]);
    final start = find.byKey(const Key('cardio_timer_toggle'));
    await revealClear(tester, start);
    await tester.tap(start);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('live_now_page')), findsOneWidget);
    expect(find.byKey(const Key('live_heart_rate')), findsOneWidget);
    expect(find.text('WARM-UP'), findsOneWidget);
    expect(find.text('Phase 1 of 3'.toUpperCase()), findsOneWidget);
    expect(find.textContaining('Then Work'), findsOneWidget);

    await tick(tester, 7);
    expect(find.byKey(const Key('live_phase_countdown')), findsOneWidget);
    expect(find.text('WORK IN'), findsOneWidget);
    expect(
      find.byKey(const Key('live_heart_rate')),
      findsOneWidget,
      reason: 'the countdown keeps the heart rate in view',
    );
    await tick(tester, 3);
    expect(find.byKey(const Key('phase_banner')), findsOneWidget);
    expect(find.text('WORK'), findsWidgets);
    expect(haptics.played, contains(phaseChangePattern));
    expect(signals.beeps, contains(RestBeep.end));
    expect(signals.beeps.where((b) => b == RestBeep.lastTick), hasLength(3));
    await tick(tester, 3);
    expect(find.byKey(const Key('phase_banner')), findsNothing);
    expect(find.text('Phase 2 of 3'.toUpperCase()), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('live_timeline_page')), findsOneWidget);
    expect(find.text('1:27 to go'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('live_finish')));
    await tester.pumpAndSettle();
    await close(tester);
  });

  testWidgets('with phase cues and haptics off the change is quiet', (
    tester,
  ) async {
    await open(
      tester,
      [
        cardioSlot(
          CardioSession(
            type: CardioSessionType.intervals,
            modality: CardioModality.treadmill,
            segments: [_seg(SegmentKind.warmup, 5), _seg(SegmentKind.work, 60)],
          ),
          id: 's.tm',
          exerciseId: 'tm',
        ),
      ],
      prefs: {AppPrefs.keyPhaseHaptics: false, AppPrefs.keyPhaseCues: false},
    );
    final start = find.byKey(const Key('cardio_timer_toggle'));
    await revealClear(tester, start);
    await tester.tap(start);
    await tester.pump();
    await tick(tester, 6);
    expect(find.byKey(const Key('live_phase_countdown')), findsNothing);
    expect(find.byKey(const Key('phase_banner')), findsNothing);
    expect(haptics.played, isEmpty);
    expect(signals.beeps, isEmpty);
    expect(find.text('WORK'), findsOneWidget, reason: 'the page still moves');
    await tester.tap(find.byKey(const Key('live_finish')));
    await tester.pumpAndSettle();
    await close(tester);
  });

  testWidgets('a guided segment says the range to stay in under the heart '
      'rate and brackets its zones', (tester) async {
    await open(tester, [
      cardioSlot(
        buildGuidedSession(
          GuidedIntent.fatBurn,
          CardioModality.treadmill,
          minutes: 15,
        ),
        id: 's.tm',
        exerciseId: 'tm',
      ),
    ]);
    final start = find.byKey(const Key('cardio_timer_toggle'));
    await revealClear(tester, start);
    await tester.tap(start);
    await tester.pump();
    await tick(tester, 4);
    expect(find.byKey(const Key('live_now_page')), findsOneWidget);
    expect(find.byKey(const Key('live_target_line')), findsOneWidget);
    expect(find.byKey(const Key('zone_target')), findsOneWidget);
    expect(tester.takeException(), isNull);

    // iPhone 13 mini, text at 160 %: the page scrolls rather than overflow.
    tester.view.physicalSize = const Size(1125, 2436);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tick(tester, 1);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('live_finish')));
    await tester.pumpAndSettle();
    await close(tester);
  });

  /// A guided run on the treadmill, started and open full screen.
  Future<String> startGuided(
    WidgetTester tester, {
    Map<String, Object?> prefs = const {},
    List<Override> overrides = const [],
  }) async {
    final id = await open(
      tester,
      [
        cardioSlot(
          buildGuidedSession(
            GuidedIntent.fatBurn,
            CardioModality.treadmill,
            minutes: 15,
          ),
          id: 's.tm',
          exerciseId: 'tm',
        ),
      ],
      prefs: prefs,
      overrides: overrides,
    );
    final start = find.byKey(const Key('cardio_timer_toggle'));
    await revealClear(tester, start);
    await tester.tap(start);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    return id;
  }

  String textOf(WidgetTester tester, String key) =>
      tester.widget<Text>(find.byKey(Key(key))).data!;

  testWidgets('Restart phase gives the phase its whole time again, also while '
      'paused, and Undo takes it back', (tester) async {
    await startGuided(tester);
    final restart = find.byKey(const Key('live_restart_phase'));
    await tick(tester, 1);
    final whole = textOf(tester, 'live_phase_left');
    await tick(tester, 40);
    final later = textOf(tester, 'live_phase_left');
    expect(later, isNot(whole));

    await tester.tap(find.byKey(const Key('live_pause')));
    await tester.pump();
    expect(find.byKey(const Key('live_next')), findsNothing);
    await tester.tap(restart);
    await tester.pump(const Duration(milliseconds: 400));
    final over = textOf(tester, 'live_phase_left');
    expect(over, isNot(later));
    expect(find.text('Phase restarted'), findsOneWidget);
    await tick(tester, 2);
    expect(textOf(tester, 'live_phase_left'), over, reason: 'still paused');

    await tester.tap(find.text('Undo'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(textOf(tester, 'live_phase_left'), later);
    // The notice lies over the button until it has faded out.
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(restart);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('live_pause'))); // Resume
    await tick(tester, 1);
    expect(textOf(tester, 'live_phase_left'), whole);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('live_finish')));
    await tester.pumpAndSettle();
    await close(tester);
  });

  testWidgets('a guided segment says when the watch stands in for a silent '
      'strap, and names the strap once it sends', (tester) async {
    final watch = _Watch();
    final strap = _Strap();
    final id = await startGuided(
      tester,
      prefs: {AppPrefs.keyStrapId: 'h10', AppPrefs.keyStrapName: 'Polar H10'},
      overrides: [
        watchChannelProvider.overrideWithValue(watch),
        strapLinkProvider.overrideWithValue(strap),
      ],
    );
    String source() => tester
        .widget<Text>(find.byKey(const Key('live_heart_source')))
        .textSpan!
        .toPlainText(includePlaceholders: false);
    expect(source(), 'Waiting for heart rate');

    watch.readings.add(
      WatchLive(workoutId: id, at: now, heartRate: 152, source: 'Apple Watch'),
    );
    await tick(tester, 1);
    expect(textOf(tester, 'live_heart_rate'), '152');
    expect(source(), 'Polar H10 is not sending · using Apple Watch');
    expect(find.byKey(const Key('live_target_line')), findsOneWidget);

    strap.events.add(const StrapBeat(HeartRateMeasurement(bpm: 92)));
    await tick(tester, 1);
    expect(textOf(tester, 'live_heart_rate'), '92');
    expect(source(), 'Heart rate from Polar H10');
    await tester.tap(find.byKey(const Key('live_finish')));
    await tester.pumpAndSettle();
    await close(tester);
  });
}
