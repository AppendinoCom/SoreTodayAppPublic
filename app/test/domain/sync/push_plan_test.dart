import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/exercise_library_service.dart';
import 'package:soretoday/domain/export/auto_backup.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/sync/push_plan.dart';
import 'package:soretoday/domain/sync/sync_collection.dart';
import 'package:soretoday/domain/sync/sync_rows.dart';
import 'package:soretoday/domain/sync/sync_scope.dart';

const t1 = '2026-12-06T10:00:00.000000Z';

OutboxEntry entry(SyncCollection c, String id, {String? parent}) =>
    OutboxEntry(collection: c, id: id, parentId: parent, changedAt: t1);

RowKey key(SyncCollection c, String id) => (collection: c, id: id);

List<String> sent(PushPlan plan) => [
  for (final batch in plan.batches)
    for (final row in batch)
      '${row.collection.wireName}/${row.id}${row.isDeleted ? ' x' : ''}',
];

void main() {
  test('rows go up whole, written when they changed; gone rows as '
      'deleted', () {
    final plan = planPush(
      [entry(SyncCollection.gyms, 'g1'), entry(SyncCollection.gyms, 'g2')],
      {
        key(SyncCollection.gyms, 'g1'): {'name': 'Home'},
      },
    );
    final rows = plan.batches.single;
    expect(rows.last.toWire(), {
      'id': 'g1',
      'updated_at': t1,
      'deleted': false,
      'data': {'name': 'Home'},
    });
    // Deletions go first.
    expect(rows.first.toWire(), {
      'id': 'g2',
      'updated_at': t1,
      'deleted': true,
    });
  });

  test('parents go first, and deletions before writes', () {
    final plan = planPush(
      [
        entry(SyncCollection.loggedSets, 'new', parent: 'we'),
        entry(SyncCollection.loggedSets, 'old', parent: 'we'),
        entry(SyncCollection.workoutExercises, 'we', parent: 'w'),
        entry(SyncCollection.workouts, 'w'),
      ],
      {
        key(SyncCollection.workouts, 'w'): {},
        key(SyncCollection.workoutExercises, 'we'): {'workout_id': 'w'},
        key(SyncCollection.loggedSets, 'new'): {'workout_exercise_id': 'we'},
      },
    );
    expect(sent(plan), [
      'workouts/w',
      'workout_exercises/we',
      'logged_sets/old x',
      'logged_sets/new',
    ]);
  });

  test('a deleted workout goes up alone: the server keeps what hung under '
      'it, in case another device logged into it', () {
    final plan = planPush([
      entry(SyncCollection.workouts, 'w'),
      entry(SyncCollection.workoutExercises, 'we', parent: 'w'),
      entry(SyncCollection.loggedSets, 's', parent: 'we'),
      entry(SyncCollection.loggedSets, 'other', parent: 'kept'),
    ], {});
    expect(sent(plan), ['workouts/w x', 'logged_sets/other x']);
    expect([for (final e in plan.dropped) e.id], ['we', 's']);
  });

  test('the device’s own settings and the plain library stay here', () {
    final plan = planPush(
      [
        entry(SyncCollection.settings, 'themeMode'),
        entry(SyncCollection.settings, 'weightUnit'),
        entry(SyncCollection.exercises, 'lib.squat'),
        entry(SyncCollection.exercises, 'lib.bench'),
      ],
      {
        key(SyncCollection.settings, 'themeMode'): {'value': 'dark'},
        key(SyncCollection.settings, 'weightUnit'): {'value': 'kg'},
        key(SyncCollection.exercises, 'lib.squat'): {
          'source': 'library',
          'video_url': null,
          'note': null,
          'is_archived': false,
        },
        key(SyncCollection.exercises, 'lib.bench'): {
          'source': 'library',
          'video_url': null,
          'note': 'Pause',
          'is_archived': false,
        },
      },
    );
    expect(sent(plan), ['exercises/lib.bench', 'settings/weightUnit']);
    expect({for (final e in plan.dropped) e.id}, {'themeMode', 'lib.squat'});
  });

  test('a library exercise put back as it came goes up while the account '
      'holds its change', () {
    const plain = {
      'source': 'library',
      'video_url': null,
      'note': null,
      'is_archived': false,
    };
    final plan = planPush(
      [
        entry(SyncCollection.exercises, 'lib.squat'),
        entry(SyncCollection.exercises, 'lib.bench'),
      ],
      {
        key(SyncCollection.exercises, 'lib.squat'): plain,
        key(SyncCollection.exercises, 'lib.bench'): plain,
      },
      libraryChanges: {'lib.squat'},
    );
    expect(sent(plan), ['exercises/lib.squat']);
    expect([for (final e in plan.dropped) e.id], ['lib.bench']);
  });

  test('big outboxes go up in batches of the server’s limit', () {
    final plan = planPush(
      [for (var i = 0; i < 5; i++) entry(SyncCollection.gyms, 'g$i')],
      {},
      maxRows: 2,
    );
    expect([for (final b in plan.batches) b.length], [2, 2, 1]);
  });

  test('the library version is the device’s own setting', () {
    expect(deviceOnlySettings, contains(libraryVersionKey));
  });

  test('the folder of the automatic backup is the device’s own setting', () {
    expect(deviceOnlySettings, contains(AutoBackupSetup.key));
  });

  test('how the timer sounds stays on the device', () {
    expect(
      deviceOnlySettings,
      containsAll(<String>[
        AppPrefs.keyTimerBeep,
        AppPrefs.keyTimerVibration,
        AppPrefs.keyTimerLowersAudio,
      ]),
    );
    expect(
      isSyncedRow(SyncCollection.settings, AppPrefs.keyTimerLowersAudio, {}),
      isFalse,
    );
  });

  test('moments go up as the server writes them', () {
    expect(
      instantOf(DateTime.utc(2026, 12, 5, 10, 0, 0, 123, 456)),
      '2026-12-05T10:00:00.123456Z',
    );
    expect(
      normalInstant('2026-12-05T11:00:00.1+01:00'),
      '2026-12-05T10:00:00.100000Z',
    );
  });
}
