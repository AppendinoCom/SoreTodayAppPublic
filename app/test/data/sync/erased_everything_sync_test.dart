import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/data_reset_service.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/domain/sync/sync_collection.dart';

import '../../support/fake_sync_server.dart';
import '../../support/sync_devices.dart';

/// When the rows were written, and when the lifter deleted all of them:
/// before anything a test does now.
const base = '2025-12-01T08:00:00.000000Z';
const deletedAt = '2025-12-05T08:00:00.000000Z';
final t0 = DateTime.utc(2025, 12);

/// "Delete everything" on one phone, on the server and on the phone that
/// was offline meanwhile (`docs/SYNC_AND_API.md`, rule 7).
void main() {
  late FakeSyncServer server;
  late TestDevice phone;
  late TestDevice other;

  setUp(() async {
    server = FakeSyncServer(now: () => DateTime.utc(2030));
    phone = TestDevice(server);
    other = TestDevice(server);
    await phone.signIn();
    await other.signIn();
  });
  tearDown(() async {
    await phone.close();
    await other.close();
  });

  /// A followed program with one change, and a note; on both phones.
  Future<void> syncedData() async {
    final db = phone.db;
    await db
        .into(db.programs)
        .insert(
          ProgramsCompanion.insert(
            id: 'p1',
            name: 'My plan',
            document: '{"id":"p1","name":"My plan","days":[]}',
          ),
        );
    await db
        .into(db.programRuns)
        .insert(
          ProgramRunsCompanion.insert(
            programId: 'p1',
            cycle: 1,
            isActive: true,
            startedAt: t0,
          ),
        );
    await db
        .into(db.slotChanges)
        .insert(
          SlotChangesCompanion.insert(
            id: 'c1',
            programId: 'p1',
            slotId: 'bench',
            cycle: 1,
            weekNumber: 1,
            dayId: 'd1',
          ),
        );
    await db
        .into(db.exerciseNotes)
        .insert(
          ExerciseNotesCompanion.insert(
            id: 'n1',
            exerciseId: 'bench',
            body: 'Elbows in',
            createdAt: t0,
          ),
        );
    await phone.allChangedAt(base);
    await phone.sync();
    await other.sync();
  }

  Future<void> deleteOnPhone() async {
    await DataResetService(phone.db).deleteEverything();
    await phone.allChangedAt(deletedAt);
    await phone.sync();
  }

  Future<List<int>> countsOn(TestDevice device) async => [
    for (final table in <TableInfo<Table, Object?>>[
      device.db.programs,
      device.db.programRuns,
      device.db.slotChanges,
      device.db.exerciseNotes,
    ])
      (await device.db.select(table).get()).length,
  ];

  Future<void> changeRun(TestDevice device) =>
      (device.db.update(device.db.programRuns))
          .write(const ProgramRunsCompanion(cycle: Value(2)));

  test('the server erases all of it, and the other phone drops it', () async {
    await syncedData();
    await deleteOnPhone();
    expect(server.erasures, [
      ['everything'],
    ]);
    for (final (collection, id) in [
      (SyncCollection.programs, 'p1'),
      (SyncCollection.programRuns, 'p1'),
      (SyncCollection.slotChanges, 'c1'),
      (SyncCollection.exerciseNotes, 'n1'),
    ]) {
      expect(server.live(collection, id), isNull);
      expect(server.leftOf(collection, id), isNull);
    }
    await other.sync();
    expect(await countsOn(other), [0, 0, 0, 0]);
  });

  test('a server that does not know it yet is asked again', () async {
    await syncedData();
    server.eraseParts = {'history', 'wellness'};
    await deleteOnPhone();
    expect(server.erasures, isEmpty);
    server.eraseParts.add('everything');
    await phone.sync();
    await phone.sync();
    expect(server.erasures, [
      ['everything'],
    ]);
  });

  test('a run changed offline since brings its whole program back', () async {
    await syncedData();
    await deleteOnPhone();
    await changeRun(other);
    await other.sync();
    expect(await countsOn(other), [1, 1, 1, 0]);
    expect(await other.store.outbox(), isEmpty);
    // In one batch, so the server never had the program without its run.
    expect(server.pushes.last.keys, [
      'programs',
      'program_runs',
      'slot_changes',
    ]);
    await phone.sync();
    expect(await countsOn(phone), [1, 1, 1, 0]);
    expect((await phone.db.select(phone.db.programRuns).getSingle()).cycle, 2);
  });

  test('a change from before the deletion goes with the rest', () async {
    await syncedData();
    await deleteOnPhone();
    await changeRun(other);
    await other.allChangedAt('2025-12-04T08:00:00.000000Z');
    await other.sync();
    expect(await countsOn(other), [0, 0, 0, 0]);
    expect(await other.store.outbox(), isEmpty);
  });
}
