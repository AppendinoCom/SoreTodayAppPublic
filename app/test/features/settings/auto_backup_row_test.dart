import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/auto_backup/backup_folder_access.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/domain/export/backup_codec.dart';

import '../../support/fake_backup_folder.dart';
import '../../support/test_database.dart';
import 'settings_harness.dart';

void main() {
  late AppDatabase db;
  late FakeBackupFolder folder;

  setUp(() {
    db = testDatabase();
    folder = FakeBackupFolder();
  });
  tearDown(() => db.close());

  Future<SettingsHarness> open(WidgetTester tester) async {
    final harness = SettingsHarness(
      tester,
      db,
      overrides: [backupFolderAccessProvider.overrideWithValue(folder)],
    );
    await harness.pump();
    await harness.reveal(find.text('Automatic backup'));
    return harness;
  }

  testWidgets('picking a folder turns the automatic backup on', (tester) async {
    final harness = await open(tester);
    expect(
      find.textContaining('one backup file in a folder you choose'),
      findsOneWidget,
    );

    await harness.tapRow('data_auto_backup');

    expect(find.text('Backups will be saved to iCloud'), findsOneWidget);
    expect(
      find.textContaining(
        'the backup file in iCloud is updated. It leaves out health data, '
        'heart rate and workouts from',
      ),
      findsOneWidget,
    );
    expect(decodeBackup(folder.writes.single.text).exportedAt, testNow);
  });

  // A notice may sit over the row; it leaves on its own.
  Future<void> letNoticeGo(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
  }

  testWidgets('the sheet backs up now and turns it off', (tester) async {
    final harness = await open(tester);
    await harness.tapRow('data_auto_backup');
    await letNoticeGo(tester);

    await harness.tapRow('data_auto_backup');
    await tester.tap(find.text('Back up now'));
    await tester.pumpAndSettle();
    expect(folder.writes, hasLength(2));
    expect(find.text('Backup saved to iCloud'), findsOneWidget);
    await letNoticeGo(tester);

    await harness.tapRow('data_auto_backup');
    await tester.tap(find.text('Turn off'));
    await tester.pumpAndSettle();
    expect(find.text('Automatic backup turned off'), findsOneWidget);
    expect(
      find.textContaining('one backup file in a folder you choose'),
      findsOneWidget,
    );
  });

  testWidgets('a folder that cannot be reached is shown on the row', (
    tester,
  ) async {
    final harness = await open(tester);
    folder.failWith = const BackupFolderLost();
    await harness.tapRow('data_auto_backup');

    expect(find.text("Couldn't save the backup to iCloud"), findsOneWidget);
    expect(
      find.text("Can't reach iCloud any more. Tap to choose the folder again."),
      findsOneWidget,
    );
  });
}
