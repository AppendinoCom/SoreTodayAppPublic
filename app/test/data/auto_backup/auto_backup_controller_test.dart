import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/auto_backup/auto_backup_controller.dart';
import 'package:soretoday/data/auto_backup/backup_folder_access.dart';
import 'package:soretoday/data/export_service.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/wellness/wellness_repository.dart';
import 'package:soretoday/domain/export/backup_codec.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';

import '../../support/fake_backup_folder.dart';
import '../../support/test_database.dart';

final _now = DateTime.utc(2026, 12, 13, 18, 30);

void main() {
  late ProviderContainer container;
  late FakeBackupFolder folder;

  setUp(() {
    final db = testDatabase();
    folder = FakeBackupFolder();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => _now),
        backupFolderAccessProvider.overrideWithValue(folder),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });
  });

  AutoBackupController controller() =>
      container.read(autoBackupProvider.notifier);

  Future<AutoBackupSetup> stored() async => AutoBackupSetup.fromJson(
    (await container
        .read(settingsRepositoryProvider)
        .all())[AutoBackupSetup.key],
  );

  test('picking a folder turns it on and writes the first backup', () async {
    expect(await controller().chooseFolder(), isTrue);

    final write = folder.writes.single;
    expect(write.token, 'folder-1');
    expect(write.fileName, 'SoreToday-backup.json');
    expect(decodeBackup(write.text).exportedAt, _now);
    final setup = await stored();
    expect(setup.folder?.name, 'iCloud');
    expect(setup.lastAt, _now);
    expect(setup.problem, isNull);
  });

  test('health data never goes into the file (App Review 5.1.3)', () async {
    final day = CalendarDay(2026, 12, 13);
    await WellnessRepository(container.read(databaseProvider))
        .put(WellnessDay(day: day, nightHr: 53), _now);
    await controller().chooseFolder();
    expect(decodeBackup(folder.writes.single.text).wellnessDays, isEmpty);
    // The export by hand stays complete.
    final whole = await container
        .read(exportServiceProvider)
        .snapshot(at: _now);
    expect(whole.wellnessDays.single.day, day);
  });

  test('picking nothing leaves it off', () async {
    folder.toPick = null;
    expect(await controller().chooseFolder(), isNull);
    expect(folder.writes, isEmpty);
    expect((await stored()).isOn, isFalse);
  });

  test('a request while off writes nothing', () async {
    controller().request();
    await container.pump();
    await Future<void>.delayed(Duration.zero);
    expect(folder.writes, isEmpty);
  });

  test('requests during a write fold into one more write', () async {
    await controller().chooseFolder();
    folder.writes.clear();
    final gate = folder.gate = Completer<void>();

    final first = controller().backUpNow();
    await Future<void>.delayed(Duration.zero);
    controller().request();
    controller().request();
    final last = controller().backUpNow();
    gate.complete();

    expect(await first, isTrue);
    expect(await last, isTrue);
    expect(folder.writes, hasLength(2));
  });

  test('a folder that is gone is told, and the next write clears it', () async {
    await controller().chooseFolder();
    folder.failWith = const BackupFolderLost();
    expect(await controller().backUpNow(), isFalse);
    expect((await stored()).problem, AutoBackupProblem.folderLost);
    expect((await stored()).lastAt, _now, reason: 'the last good one stays');

    folder.failWith = null;
    expect(await controller().backUpNow(), isTrue);
    expect((await stored()).problem, isNull);
  });

  test('a renewed access is kept for the next write', () async {
    folder.renewTo = 'folder-2';
    await controller().chooseFolder();
    folder.renewTo = null;
    await controller().backUpNow();
    expect(folder.writes.last.token, 'folder-2');
  });

  test('turning it off stops the writes', () async {
    await controller().chooseFolder();
    await controller().turnOff();
    expect((await stored()).isOn, isFalse);
    expect(await controller().backUpNow(), isFalse);
    expect(folder.writes, hasLength(1));
  });

  test('the folder setup stays out of every backup', () async {
    await controller().chooseFolder();
    final backup = await container
        .read(exportServiceProvider)
        .snapshot(at: _now);
    expect(backup.settings.containsKey(AutoBackupSetup.key), isFalse);
    expect(
      decodeBackup(folder.writes.single.text).settings.keys,
      isNot(contains(AutoBackupSetup.key)),
    );
  });

  test('a backup of another phone does not bring its folder along', () async {
    await controller().chooseFolder();
    final backup = await container
        .read(exportServiceProvider)
        .snapshot(at: _now);
    final foreign = decodeBackup(
      encodeBackup(backup).replaceFirst(
        '"settings":{',
        '"settings":{"autoBackup":{"token":"other-phone","name":"X"},',
      ),
    );
    await container.read(exportServiceProvider).restore(foreign);
    expect((await stored()).folder?.token, 'folder-1');
  });
}
