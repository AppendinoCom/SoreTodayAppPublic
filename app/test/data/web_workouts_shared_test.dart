import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/sync/account_store.dart';
import 'package:soretoday/data/sync/sync_store.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/data/workout_session_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot_change.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/program_resolver.dart';
import 'package:soretoday/domain/sync/sync_collection.dart';
import 'package:soretoday/domain/sync/sync_rows.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/workout_day.dart';

import '../support/shared_sheets.dart';
import '../support/test_database.dart';

const _collections = [
  SyncCollection.workouts,
  SyncCollection.workoutExercises,
  SyncCollection.loggedSets,
];

List<SyncRow> _rows(Object? json) => [
  for (final collection in _collections)
    for (final row in casesOf(
      json! as Map<String, Object?>,
      collection.wireName,
    ))
      SyncRow.fromWire(collection, {
        ...row,
        'updated_at': '2026-12-22T10:00:00.000000Z',
      }),
];

/// Workouts trained on the web, read by the app as its own; the API test
/// of the same file checks that the web leaves these rows
/// (`fixtures/web-workouts.json`).
void main() {
  final shared = sharedFixture('web-workouts');
  final program = Program.fromJson(shared['program']! as Map<String, Object?>);
  final routine = Routine.fromJson(shared['routine']! as Map<String, Object?>);
  late AppDatabase db;
  late SyncStore store;

  setUp(() async {
    db = testDatabase();
    store = SyncStore(db);
    await AccountStore(db).adopt('lifter', sendAll: false);
  });
  tearDown(() => db.close());

  /// What the web kept in the program for this and later workouts.
  List<SlotChange> changesOf(Object? plans) => [
    for (final change in casesOf({
      'slot_changes': <Object?>[],
      ...?plans as Map<String, Object?>?,
    }, 'slot_changes'))
      SlotChange(
        slotId: change['slot_id']! as String,
        cycle: change['cycle']! as int,
        weekNumber: change['week_number']! as int,
        dayId: change['day_id']! as String,
        patch: change['patch'] as Map<String, Object?>?,
        changedAt: DateTime.parse(change['changed_at']! as String),
      ),
  ];

  Routine? planOf(Workout workout, List<SlotChange> changes) {
    final position = workout.position;
    if (position == null) return workout.plan;
    final day = resolveRunDay(
      program,
      changes,
      cycle: position.cycle,
      weekNumber: position.weekNumber,
      dayId: position.dayId,
    );
    return withWorkoutChanges(day, workout.slotPatches);
  }

  for (final c in casesOf(shared)) {
    test('the app reads: ${c['name']}', () async {
      final rows = _rows(c['rows']);
      await store.applyPage(rows, cursor: 1);
      final workout = (await WorkoutRepository(db).find(rows.first.id))!;
      expect(workout.completedAt, isNotNull);
      final sheets = buildWorkoutSheets(
        plan: planOf(workout, changesOf(c['plans'])),
        workout: workout,
      );
      expect(sheetTexts(sheets), c['sheets']);
      // A routine changed for good reads as the workout was planned.
      final plans = c['plans'] as Map<String, Object?>?;
      if (plans?['routines'] case final List<Object?> routines) {
        final kept = Routine.fromJson(routines.single! as Map<String, Object?>);
        expect(kept.toJson(), workout.plan!.toJson());
      }
      // Nothing is lost on the way back up.
      final live = await store.live([for (final row in rows) row.key]);
      expect(live, {for (final row in rows) row.key: row.data});
    });
  }

  test('the app writes the rows the web goes on from', () async {
    final app = casesOf(shared).firstWhere((c) => c['app'] != null)['app'];
    final names = ['s1/lib.0025', 's1/lib.0025/working0', '?', '?'].iterator;
    String newId() => (names..moveNext()).current;
    final at = DateTime.utc(2026, 12, 22, 9);
    final workouts = WorkoutRepository(db, newId: newId);
    await workouts.start(
      id: 'w3',
      at: at,
      plan: routine,
      routineId: routine.id,
      name: routine.name,
    );
    await workouts.logSet(
      'w3',
      exerciseId: 'lib.0025',
      slotId: 's1',
      set: LoggedSet(
        type: SetType.working,
        index: 0,
        loggedAt: at.add(const Duration(minutes: 4)),
        weight: 80,
        reps: 8,
        rir: 1,
      ),
    );
    await WorkoutSessionRepository(db).setExtraSets(
      'w3',
      exerciseId: 'lib.0025',
      slotId: 's1',
      extraSets: {SetType.working: 1},
    );
    await workouts.pause('w3', at.add(const Duration(minutes: 6)));
    final rows = _rows(app);
    final live = await store.live([for (final row in rows) row.key]);
    for (final row in rows) {
      final written = live[row.key]!;
      for (final MapEntry(:key, :value) in row.data!.entries) {
        expect(written[key], value, reason: '${row.id} $key');
      }
    }
  });
}
