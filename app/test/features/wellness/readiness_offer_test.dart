import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soretoday/app/app.dart';
import 'package:soretoday/data/wellness/check_in_repository.dart';
import 'package:soretoday/domain/today/today_outlook.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/readiness_offer.dart';
import 'package:soretoday/domain/wellness/readiness_plan.dart';
import 'package:soretoday/features/wellness/readiness/plan_today.dart';
import 'package:soretoday/features/wellness/readiness/readiness_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/readiness_answer.dart';
import 'package:soretoday/domain/wellness/readiness_confidence.dart';

import '../../support/fake_health_store.dart';
import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../body_weight/body_harness.dart';
import 'readiness_harness.dart';

const _offer = Key('low_day_offer');

/// Legs on Saturday, the day of [trainingNow]: four sets of squats.
const _program = Program(
  id: 'lp',
  name: 'Saturday Legs',
  days: [
    Routine(
      id: 'lo',
      name: 'Lower',
      slots: [
        Slot(
          id: 'lo.squat',
          exerciseId: 'squat',
          sets: [PlannedSet(), PlannedSet(), PlannedSet(), PlannedSet()],
        ),
      ],
    ),
  ],
  weeks: [ProgramWeek()],
  schedule: [ScheduleEntry(weekday: 6, dayId: 'lo')],
);

/// A run-down night: HRV far under the normal, the heart rate far over,
/// four hours asleep.
Future<void> _lowDay(AppDatabase db) =>
    watchNights(db, hrv: 30, nightHr: 70, asleepMinutes: 240);

/// A Moderate night in the hold zone (Readiness under 50).
Future<void> _holdDay(AppDatabase db) => watchNights(db, hrv: 53, nightHr: 55);

/// The offers of later slices switched on, as slices 3 and 4 will.
final _allOffers = [
  readinessPlanSwitchesProvider.overrideWithValue(
    const ReadinessPlanSwitches(holdOffer: true, cardioOffer: true),
  ),
];

String? _text(WidgetTester tester, String key) {
  final found = find.byKey(Key(key));
  return found.evaluate().isEmpty ? null : tester.widget<Text>(found).data;
}

String _body(WidgetTester tester) => tester
    .widget<RichText>(
      find.descendant(
        of: find.byKey(const Key('readiness_offer_body')),
        matching: find.byType(RichText),
      ),
    )
    .text
    .toPlainText();

Future<void> _storeAnswer(AppDatabase db, ReadinessAnswer answer) =>
    SettingsRepository(db)
        .put(ReadinessAnswers.settingsKeyOf(readinessToday), answer.toJson());

ReadinessView _todayView(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(SoreTodayApp)))
        .read(readinessViewProvider(readinessToday));

Future<WellnessPrefs> _stored(AppDatabase db) async =>
    AppPrefs.fromMap(await SettingsRepository(db).all()).wellness;

Future<void> _openStrain(WidgetTester tester) async {
  await openTab(tester, 'Wellness');
  await tester.tap(find.byKey(const Key('wellness_dial_strain')));
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    final programs = ProgramRepository(db);
    await programs.save(_program);
    await programs.activate('lp', cycle: 1, at: trainingNow);
  });
  tearDown(() => db.close());

  testWidgets('a Low day offers a lighter session; as planned puts it away', (
    tester,
  ) async {
    await wellnessOn(db);
    await _lowDay(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(
      tester.widget<Text>(find.byKey(const Key('today_readiness_band'))).data,
      'Low',
    );
    expect(find.byKey(_offer), findsOneWidget);
    for (final choice in ['lighter', 'move', 'asPlanned']) {
      expect(
        find.byKey(ValueKey('low_day_$choice')),
        findsOneWidget,
        reason: choice,
      );
    }

    await tapOn(tester, find.byKey(const ValueKey('low_day_asPlanned')));
    expect(find.byKey(_offer), findsNothing);
    final prefs = await _stored(db);
    expect(
      prefs.planAnswers.on(readinessToday)!.choice,
      ReadinessChoice.asPlanned,
    );
  });

  testWidgets('Go lighter marks the session lighter for today', (tester) async {
    await wellnessOn(db);
    await _lowDay(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await tapOn(tester, find.byKey(const ValueKey('low_day_lighter')));
    expect(find.byKey(_offer), findsNothing);
    expect(find.byKey(const Key('lighter_today_chip')), findsOneWidget);
    final prefs = await _stored(db);
    final answer = prefs.planAnswers.on(readinessToday)!;
    expect(answer.choice, ReadinessChoice.lighter);
    expect(answer.band, ReadinessBand.low);
    expect(answer.confidence, ReadinessConfidence.full);
    // Applied when the session starts, once.
    expect(answer.applied, isFalse);

    // The notice with Undo goes away by itself first.
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    await tapOn(tester, find.byKey(const ValueKey('today_start_day')));
    final repository = WorkoutRepository(db);
    final id = await repository.latestOpenWorkoutId(
      since: trainingNow.subtract(const Duration(hours: 12)),
    );
    expect((await _stored(db)).planAnswers.on(readinessToday)!.applied, isTrue);
    final squat = (await repository.find(id!))!.exercises.single;
    // Four working sets: the last one is left out.
    expect(squat.removedSets, {
      SetType.working: [3],
    });
  });

  testWidgets('Today shows the day as Go lighter will start it', (
    tester,
  ) async {
    await wellnessOn(db);
    await _lowDay(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.textContaining('4 sets'), findsWidgets);
    await tapOn(tester, find.byKey(const ValueKey('low_day_lighter')));
    expect(find.textContaining('3 sets'), findsWidgets);
    expect(find.textContaining('4 sets'), findsNothing);
    // Taken back: as planned again.
    await tapOn(tester, find.text('Undo'));
    expect(find.textContaining('4 sets'), findsWidgets);
  });

  testWidgets('so it does when the day applies on its own, unasked', (
    tester,
  ) async {
    await wellnessOn(
      db,
      more: {WellnessPrefs.keyReadinessApplies: ReadinessApplies.auto.name},
    );
    await _lowDay(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect((await _stored(db)).planAnswers.on(readinessToday), isNull);
    expect(find.textContaining('3 sets'), findsWidgets);
  });

  testWidgets('Readiness adjusts suggestions off: never an offer', (
    tester,
  ) async {
    await wellnessOn(db, more: {WellnessPrefs.keyReadinessAdjusts: false});
    await _lowDay(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.byKey(const Key('today_readiness')), findsOneWidget);
    expect(find.byKey(_offer), findsNothing);
  });

  testWidgets('an ordinary day: no offer', (tester) async {
    await wellnessOn(db);
    await watchNights(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.byKey(_offer), findsNothing);
  });

  testWidgets('a High day with a session planned says it is a good day', (
    tester,
  ) async {
    await wellnessOn(db);
    await watchNights(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(
      tester.widget<Text>(find.byKey(const Key('today_readiness_band'))).data,
      'High',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('today_readiness_line'))).data,
      'Readiness is high. A good day for Lower.',
    );
    expect(find.byKey(_offer), findsNothing);
  });

  testWidgets(
    'a hold-zone day: Keep your weights today?, Undo brings it back',
    (tester) async {
      await wellnessOn(db);
      await _holdDay(db);
      await pumpBodyApp(
        tester,
        db,
        health: FakeHealthStore(),
        overrides: _allOffers,
      );
      expect(
        _text(tester, 'readiness_offer_title'),
        'Keep your weights today?',
      );
      expect(_body(tester), startsWith('Same weights as last time'));
      expect(find.byKey(const ValueKey('low_day_hold')), findsOneWidget);
      expect(find.byKey(const ValueKey('low_day_asPlanned')), findsOneWidget);
      expect(find.byKey(const ValueKey('low_day_move')), findsNothing);

      await tapOn(tester, find.byKey(const ValueKey('low_day_hold')));
      expect(find.byKey(_offer), findsNothing);
      expect(find.text('Lower: weights kept for today'), findsOneWidget);
      expect(
        _text(tester, 'today_readiness_line'),
        'Lower: same weights as last time, today only.',
      );
      expect(find.byKey(const Key('readiness_answer_change')), findsOneWidget);
      expect(find.byKey(const Key('weights_kept_chip')), findsOneWidget);
      final answer = (await _stored(db)).planAnswers.on(readinessToday)!;
      expect(answer.level, ReadinessLevel.hold);
      expect(answer.choice, ReadinessChoice.hold);
      expect(answer.band, ReadinessBand.moderate);
      expect(answer.score, lessThan(50));

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.byKey(_offer), findsOneWidget);
      expect((await _stored(db)).planAnswers.on(readinessToday), isNull);
    },
  );

  testWidgets('the hold offer is on as shipped (slice 3)', (tester) async {
    await wellnessOn(db);
    await _holdDay(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(_text(tester, 'readiness_offer_title'), 'Keep your weights today?');
    expect(find.byKey(_offer), findsOneWidget);
  });

  testWidgets('a cardio-only Low day: Easier cardio today?', (tester) async {
    await wellnessOn(db);
    await _lowDay(db);
    await pumpBodyApp(
      tester,
      db,
      health: FakeHealthStore(),
      overrides: [
        ..._allOffers,
        planTodayProvider.overrideWithValue(
          const PlanToday(
            cardio: Upcoming(
              kind: PlannedKind.cardio,
              title: 'Tempo run',
              minutes: 40,
            ),
          ),
        ),
      ],
    );
    expect(_text(tester, 'readiness_offer_title'), 'Easier cardio today?');
    expect(_body(tester), startsWith('Tempo run at an easy pace (zone 2)'));
    expect(find.text('Make it easier'), findsOneWidget);
    expect(find.text('Move it'), findsOneWidget);
    expect(find.text('As planned'), findsOneWidget);

    await tapOn(tester, find.byKey(const ValueKey('low_day_lighter')));
    expect(find.text('Cardio made easier for today'), findsOneWidget);
    expect(_text(tester, 'today_readiness_line'), 'Tempo run is easier today.');
  });

  testWidgets('the cardio-only offer is off where the switch is off', (
    tester,
  ) async {
    await wellnessOn(db);
    await _lowDay(db);
    await pumpBodyApp(
      tester,
      db,
      health: FakeHealthStore(),
      overrides: [
        readinessPlanSwitchesProvider.overrideWithValue(
          const ReadinessPlanSwitches(holdOffer: true),
        ),
        planTodayProvider.overrideWithValue(
          const PlanToday(
            cardio: Upcoming(kind: PlannedKind.cardio, title: 'Tempo run'),
          ),
        ),
      ],
    );
    expect(find.byKey(_offer), findsNothing);
  });

  testWidgets('Change on the answered line brings the offer back', (
    tester,
  ) async {
    await wellnessOn(db);
    await _lowDay(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    // Full confidence: no extra sentence in the body.
    expect(_body(tester), endsWith('Just for today.'));
    await tapOn(tester, find.byKey(const ValueKey('low_day_lighter')));
    expect(_text(tester, 'today_readiness_line'), 'Lower is lighter today.');
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();

    await tapOn(tester, find.byKey(const Key('readiness_answer_change')));
    expect(find.byKey(_offer), findsOneWidget);
    expect(find.byKey(const Key('lighter_today_chip')), findsNothing);
    expect((await _stored(db)).planAnswers.on(readinessToday), isNull);
  });

  testWidgets('Train as planned brings the band line back, no Change', (
    tester,
  ) async {
    await wellnessOn(db);
    await _lowDay(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await tapOn(tester, find.byKey(const ValueKey('low_day_asPlanned')));
    expect(
      _text(tester, 'today_readiness_line'),
      'Readiness is low today. An easy day may suit you.',
    );
    expect(find.byKey(const Key('readiness_answer_change')), findsNothing);
  });

  testWidgets('a stronger level asks again: hold answered, now Low', (
    tester,
  ) async {
    await wellnessOn(db);
    await _lowDay(db);
    await _storeAnswer(
      db,
      const ReadinessAnswer(
        level: ReadinessLevel.hold,
        choice: ReadinessChoice.hold,
      ),
    );
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.byKey(_offer), findsOneWidget);
    expect(_text(tester, 'readiness_offer_title'), 'Lighter today?');
    expect(find.byKey(const Key('weights_kept_chip')), findsNothing);
  });

  testWidgets('a milder level does not: lighter answered, now hold zone', (
    tester,
  ) async {
    await wellnessOn(db);
    await _holdDay(db);
    await _storeAnswer(
      db,
      const ReadinessAnswer(
        level: ReadinessLevel.lighter,
        choice: ReadinessChoice.lighter,
      ),
    );
    await pumpBodyApp(
      tester,
      db,
      health: FakeHealthStore(),
      overrides: _allOffers,
    );
    expect(find.byKey(_offer), findsNothing);
    expect(_text(tester, 'today_readiness_line'), 'Lower is lighter today.');
  });

  Future<void> startLegDay() => WorkoutRepository(db).start(
    position: const ProgramPosition(
      programId: 'lp',
      cycle: 1,
      weekNumber: 1,
      dayId: 'lo',
    ),
    at: trainingNow.subtract(const Duration(minutes: 20)),
  );

  testWidgets('a started workout locks the day: no offer', (tester) async {
    await wellnessOn(db);
    await _lowDay(db);
    await startLegDay();
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    final view = _todayView(tester);
    expect(view.started, isTrue);
    expect(view.offer, isNull);
    expect(find.byKey(_offer), findsNothing);
  });

  testWidgets('a started workout locks the answer: no Change', (tester) async {
    await wellnessOn(db);
    await _lowDay(db);
    await _storeAnswer(
      db,
      const ReadinessAnswer(
        level: ReadinessLevel.hold,
        choice: ReadinessChoice.hold,
      ),
    );
    await startLegDay();
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    final view = _todayView(tester);
    // Even a stronger level does not ask once the workout started.
    expect(view.offer, isNull);
    expect(view.answer?.choice, ReadinessChoice.hold);
    expect(view.canChange, isFalse);
  });

  testWidgets('a learning normal says so in the offer', (tester) async {
    await wellnessOn(db);
    await watchNights(db, nights: 10, hrv: 30, nightHr: 70, asleepMinutes: 240);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.byKey(_offer), findsOneWidget);
    expect(_body(tester), endsWith('Your normal is still being learned.'));
  });

  testWidgets('a check-in-only Readiness says so in the offer', (tester) async {
    await wellnessOn(db, checkIn: true);
    await CheckInRepository(db).save(
      CheckIn(
        day: readinessToday,
        rested: 1,
        soreness: 3,
        stress: 5,
        answeredAt: trainingNow,
        bedtime: const ClockTime(2, 30),
        wakeTime: const ClockTime(6, 0),
        sleepQuality: 1,
      ),
    );
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(_text(tester, 'today_readiness_band'), 'Low');
    expect(_body(tester), endsWith('From your check-in.'));
  });

  testWidgets('Strain and load: the range of a High day on the dial', (
    tester,
  ) async {
    await wellnessOn(db);
    await watchNights(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _openStrain(tester);
    expect(find.text("Today's range 55–75"), findsOneWidget);
  });

  testWidgets('Strain and load: a Low day goes up to 35', (tester) async {
    await wellnessOn(db);
    await _lowDay(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _openStrain(tester);
    expect(find.text("Today's range up to 35"), findsOneWidget);
    // The leg day still to do: what it would bring, against the range.
    expect(find.byKey(const Key('strain_target_plan')), findsOneWidget);
    expect(find.textContaining('Plan: about'), findsOneWidget);
  });

  testWidgets('Strain and load: no range without a Readiness', (tester) async {
    await wellnessOn(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _openStrain(tester);
    expect(find.byKey(const Key('strain_target_range')), findsNothing);
  });
}
