import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:soretoday/app/app.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/planned_session_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_plan.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/cardio/session_builder.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';
import 'package:soretoday/domain/wellness/readiness_answer.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';
import 'package:soretoday/features/wellness/wellness.dart';

import '../../support/fake_health_store.dart';
import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../body_weight/body_harness.dart';
import 'readiness_harness.dart';

const _offer = Key('low_day_offer');

/// A 40 minute tempo run on the treadmill, the only thing planned today.
PlannedSession get _tempo => PlannedSession(
  id: 'tempo',
  day: readinessToday,
  kind: PlannedKind.cardio,
  minutes: 40,
  cardio: const CardioItem(
    type: CardioSessionType.tempo,
    modality: CardioModality.treadmill,
  ),
);

Future<void> _lowDay(AppDatabase db) =>
    watchNights(db, hrv: 30, nightHr: 70, asleepMinutes: 240);

String? _text(WidgetTester tester, String key) {
  final found = find.byKey(Key(key));
  return found.evaluate().isEmpty ? null : tester.widget<Text>(found).data;
}

Future<ReadinessAnswer?> _answer(AppDatabase db) async =>
    AppPrefs.fromMap(await SettingsRepository(db).all()).wellness.planAnswers
        .on(readinessToday);

Future<Workout> _open(AppDatabase db) async {
  final repository = WorkoutRepository(db);
  final id = await repository.latestOpenWorkoutId(
    since: trainingNow.subtract(const Duration(hours: 12)),
  );
  return (await repository.find(id!))!;
}

int _planSeconds(Workout workout) => [
  for (final slot in workout.plan!.slots)
    for (final set in slot.sets) set.seconds ?? 0,
].fold(0, (a, b) => a + b);

int? _topEffort(Workout workout) => [
  for (final slot in workout.plan!.slots)
    for (final set in slot.sets) set.cardio?.effort ?? 0,
].reduce((a, b) => a > b ? a : b);

/// Starts the planned tempo run as Today's Start does (`startPlanned`: a
/// workout of its own whose plan is `buildSession`'s), straight through
/// the repository: the harness has no exercise library to bring the
/// treadmill in from.
Future<void> _startTempo(
  WidgetTester tester,
  AppDatabase db, {
  CardioSessionType type = CardioSessionType.tempo,
  int minutes = 40,
  String name = 'Tempo · Treadmill',
}) async {
  final plan = cardioRoutine(
    buildSession(type, CardioModality.treadmill, minutes: minutes),
    id: 'cardio-${type.name}',
    name: name,
    exerciseId: 'treadmill',
  );
  await WorkoutRepository(db)
      .start(plan: plan, at: trainingNow, name: plan.name);
  await tester.pumpAndSettle();
}

/// The cardio-only Low day as shipped (READINESS_PLAN.md §11.3, §11.5,
/// §11.13 slice 4): the offer in the cardio hero, the answer, its line and
/// chip, *Change*, the eased session at the start with its banner and
/// *Undo*, and no lifting cut.
void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    await PlannedSessionRepository(db).save(_tempo);
  });
  tearDown(() => db.close());

  testWidgets('Move it takes the planned session itself to tomorrow, and '
      'Undo brings it back', (tester) async {
    Future<List<String>> days() async => [
      for (final s in await PlannedSessionRepository(db).week(readinessToday))
        if (!s.isRest) s.day.toIso(),
    ];
    await wellnessOn(db);
    await _lowDay(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await tapOn(tester, find.byKey(const ValueKey('low_day_move')));
    expect(await days(), [readinessToday.addDays(1).toIso()]);
    expect(_text(tester, 'today_readiness_line'), 'Moved to tomorrow.');

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await days(), [readinessToday.toIso()]);
    expect(find.byKey(_offer), findsOneWidget);
  });

  testWidgets('the offer sits in the cardio hero, switched on as shipped; '
      'Make it easier answers, Change brings it back', (tester) async {
    await wellnessOn(db);
    await _lowDay(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.byKey(_offer), findsOneWidget);
    expect(_text(tester, 'readiness_offer_title'), 'Easier cardio today?');
    expect(find.text('Make it easier'), findsOneWidget);
    expect(find.text('As planned'), findsOneWidget);
    expect(find.byKey(const ValueKey('today_start_day')), findsOneWidget);
    expect(find.text('40 min'), findsOneWidget);

    await tapOn(tester, find.byKey(const ValueKey('low_day_lighter')));
    expect(find.text('Cardio made easier for today'), findsOneWidget);
    expect(find.byKey(_offer), findsNothing);
    expect(
      _text(tester, 'today_readiness_line'),
      endsWith(' is easier today.'),
    );
    expect(find.text('Easier today'), findsOneWidget);
    // The hero's minutes as eased: 10 + 19 + 5.
    expect(find.text('34 min'), findsOneWidget);
    final answer = (await _answer(db))!;
    expect(answer.choice, ReadinessChoice.lighter);
    expect(answer.cardioOnly, isTrue);

    // The notice goes away by itself first.
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    await tapOn(tester, find.byKey(const ValueKey('readiness_answer_change')));
    expect(find.byKey(_offer), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('started, the tempo run is eased: zone 2, a quarter shorter, '
      'the banner says so, and Undo puts it back', (tester) async {
    await wellnessOn(db);
    await _lowDay(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await tapOn(tester, find.byKey(const ValueKey('low_day_lighter')));
    await _startTempo(tester, db);

    var workout = await _open(db);
    final mark = workout.readiness!;
    expect(mark.level, ReadinessEase.lighter);
    expect(mark.removed, isEmpty);
    expect(mark.patched, isEmpty);
    expect(mark.cardio, hasLength(1));
    // buildSession: 10 warm-up + 25 tempo + 5 cool-down; 25 → 19 at effort 5.
    expect(_planSeconds(workout), (10 + 19 + 5) * 60);
    expect(_topEffort(workout), 5);
    // The workout screen's banner, once the notice went away.
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byKey(const ValueKey('today_start_day'))))
        .push(workoutRoute(workout.id));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'Easier cardio today: zone 2, 19:00 instead of 25:00.',
      ),
      findsOneWidget,
    );
    expect(find.text('Keep original'), findsOneWidget);

    await tapOn(tester, find.byKey(const ValueKey('readiness_banner_undo')));
    workout = await _open(db);
    expect(workout.readiness, isNull);
    expect(_planSeconds(workout), 40 * 60);
    expect(_topEffort(workout), 7);
    expect((await _answer(db))!.choice, ReadinessChoice.asPlanned);
    await closeApp(tester);
  });

  // A lifter's first cardio (2026-12-21): 15 min of intervals eased to
  // one steady part still read *Intervals*, and nothing said what changed.
  testWidgets('eased intervals are not called intervals: the banner says '
      'what replaced them, Keep original brings them back', (tester) async {
    await wellnessOn(db);
    await _lowDay(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await tapOn(tester, find.byKey(const ValueKey('low_day_lighter')));
    await _startTempo(
      tester,
      db,
      type: CardioSessionType.intervals,
      minutes: 15,
      name: 'Intervals · Treadmill',
    );
    final workout = await _open(db);
    expect(workout.readiness!.cardio, hasLength(1));
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byKey(const ValueKey('today_start_day'))))
        .push(workoutRoute(workout.id));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'Easier cardio today: 4 × 1:00 intervals replaced by 7:00 steady '
        'in zone 2.',
      ),
      findsOneWidget,
    );
    expect(find.text('Steady · zone 2'), findsOneWidget);
    expect(find.text('Intervals · Treadmill'), findsNothing);

    await tapOn(tester, find.text('Keep original'));
    expect((await _open(db)).readiness, isNull);
    expect(find.text('Intervals · Treadmill'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('Make it easier never cuts a lifting workout started that day', (
    tester,
  ) async {
    await wellnessOn(db);
    await _lowDay(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await tapOn(tester, find.byKey(const ValueKey('low_day_lighter')));
    const legs = Routine(
      id: 'r.legs',
      name: 'Legs',
      slots: [
        Slot(
          id: 'squat',
          exerciseId: 'squat',
          sets: [PlannedSet(rir: 2), PlannedSet(rir: 2), PlannedSet(rir: 2)],
        ),
      ],
    );
    await WorkoutRepository(db).start(plan: legs, at: trainingNow);
    await tester.pumpAndSettle();

    final workout = await _open(db);
    expect(workout.readiness, isNull);
    expect(workout.plan!.slots.single.sets.first.rir, 2);
    expect(workout.exercises, isEmpty);
    expect((await _answer(db))!.applied, isFalse);
    await closeApp(tester);
  });

  testWidgets('On its own: a cardio-only start is made easier with a notice', (
    tester,
  ) async {
    await wellnessOn(
      db,
      more: {WellnessPrefs.keyReadinessApplies: ReadinessApplies.auto.name},
    );
    await _lowDay(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(await _answer(db), isNull);
    await _startTempo(tester, db);

    final workout = await _open(db);
    expect(workout.readiness!.cardio, hasLength(1));
    final answer = (await _answer(db))!;
    expect(answer.auto, isTrue);
    expect(answer.cardioOnly, isTrue);
    expect(find.textContaining('made easier'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SoreTodayApp)),
    );
    expect(container.read(readinessApplierProvider).dayOf(workout), isNotNull);
    await closeApp(tester);
  });
}
