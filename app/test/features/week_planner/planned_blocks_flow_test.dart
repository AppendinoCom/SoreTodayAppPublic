import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/planned_session_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/cardio/cardio_catalogue.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';
import 'package:soretoday/domain/week_planner/planner_input.dart';

import '../../support/fitbod_app.dart';
import '../../support/reveal.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';

/// Saturday 5 December 2026 ([trainingNow]) and the Sunday after it.
final _saturday = CalendarDay(2026, 12, 5);
final _sunday = CalendarDay(2026, 12, 6);

CardioSegment _part(SegmentKind kind, int effort, int seconds) => CardioSegment(
  target: CardioTarget(kind: kind, effort: effort),
  seconds: seconds,
);

final _parts = [
  _part(SegmentKind.warmup, 2, 300),
  _part(SegmentKind.work, 8, 180),
  _part(SegmentKind.recovery, 2, 120),
  _part(SegmentKind.work, 8, 180),
  _part(SegmentKind.cooldown, 2, 300),
];

/// A ride built from blocks on the web, as sync brings it.
PlannedSession _ride(String id, CalendarDay day, {ActivityRepeat? repeat}) =>
    PlannedSession.ofActivity(
      id: id,
      day: day,
      minutes: 18,
      activity: ActivityPlan(
        type: ActivityType.ride,
        modality: CardioModality.bike,
        effort: Effort.hard,
        repeat: repeat,
      ),
      cardio: CardioItem(
        type: CardioSessionType.intervals,
        modality: CardioModality.bike,
        segments: _parts,
      ),
    );

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, String key) async {
  await reveal(tester, _key(key));
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

/// Blocks built on the web are what the phone starts, and nothing the
/// lifter does with the week on the phone takes them away.
void main() {
  late AppDatabase db;
  late PlannedSessionRepository planned;

  setUp(() async {
    db = testDatabase();
    planned = PlannedSessionRepository(db);
    await seedTraining(db);
    await seedGymLibrary(db);
    await seedGyms(db, [homeGym, bigGym], active: bigGym);
    // Read from the app's files otherwise, which a test waits for forever.
    await ExerciseRepository(db).saveAll([
      Exercise(
        id: cardioExerciseId(CardioModality.bike),
        name: 'Stationary Bike',
      ),
    ]);
    await SettingsRepository(db)
        .put(PlannerSettings.settingsKey, const PlannerSettings().toJson());
    await planned.save(_ride('today', _saturday));
    await planned.save(_ride('sunday', _sunday));
  });
  tearDown(() => db.close());

  Future<PlannedSession> item(String id) async =>
      (await planned.week(_saturday)).singleWhere((s) => s.id == id);

  testWidgets('starting one starts its blocks, and the others keep theirs', (
    tester,
  ) async {
    await pumpFitbodApp(tester, db);
    await _tap(tester, 'wp_today_open');
    await _tap(tester, 'wp_day_${_saturday.toIso()}');
    await _tap(tester, 'wp_start_today');

    final started = await item('today');
    final workout = await WorkoutRepository(db).find(started.workoutId!);
    final sets = workout!.plan!.slots.single.sets;
    expect([for (final s in sets) s.seconds], [300, 180, 120, 180, 300]);
    expect(started.cardio!.segments, _parts);
    expect((await item('sunday')).cardio!.segments, _parts);
    await closeApp(tester);
  });

  testWidgets('accepting and planning the week again keeps the blocks', (
    tester,
  ) async {
    await pumpFitbodApp(tester, db);
    await _tap(tester, 'wp_today_open');
    await _tap(tester, 'wp_accept');
    await _tap(tester, 'wp_regenerate');
    expect((await item('sunday')).cardio!.segments, _parts);
    expect((await item('sunday')).minutes, 18);
    await closeApp(tester);
  });

  testWidgets('its sheet shows the blocks, keeps them on a save and lets go '
      'of them when asked', (tester) async {
    await pumpFitbodApp(tester, db);
    await _tap(tester, 'wp_today_open');
    await _tap(tester, 'wp_day_${_sunday.toIso()}');
    await _tap(tester, 'wp_edit_sunday');
    expect(find.text('18 min, by its blocks'), findsOneWidget);
    expect(_key('act_min'), findsNothing);
    await _tap(tester, 'act_effort_moderate');
    await _tap(tester, 'act_save');
    await tester.pumpAndSettle(const Duration(seconds: 2));
    var sunday = await item('sunday');
    expect(sunday.activity!.effort, Effort.moderate);
    expect(sunday.cardio!.segments, _parts);
    expect(sunday.minutes, 18);

    // The day is still open under the sheet.
    await _tap(tester, 'wp_edit_sunday');
    await _tap(tester, 'act_remove_blocks');
    expect(_key('act_min'), findsOneWidget);
    await _tap(tester, 'act_save');
    await tester.pumpAndSettle(const Duration(seconds: 2));
    sunday = await item('sunday');
    expect(sunday.cardio!.segments, isEmpty);
    expect(sunday.minutes, 18);
    await closeApp(tester);
  });

  testWidgets('a change of every week keeps the machine and the blocks of '
      'the series', (tester) async {
    await planned.delete('sunday');
    await planned.save(
      _ride('weekly', _sunday, repeat: const ActivityRepeat()),
    );
    await pumpFitbodApp(tester, db);
    await _tap(tester, 'wp_today_open');
    await _tap(tester, 'wp_day_${_sunday.toIso()}');
    await _tap(tester, 'wp_edit_weekly@${_sunday.toIso()}');
    await _tap(tester, 'act_effort_moderate');
    await _tap(tester, 'act_weekly');
    await _tap(tester, 'act_save');
    await tester.pumpAndSettle(const Duration(seconds: 2));

    final template = (await planned.template('weekly'))!;
    expect(template.isSeries, isTrue);
    expect(template.activity!.effort, Effort.moderate);
    expect(template.activity!.modality, CardioModality.bike);
    expect(template.cardio!.segments, _parts);
    await closeApp(tester);
  });
}
