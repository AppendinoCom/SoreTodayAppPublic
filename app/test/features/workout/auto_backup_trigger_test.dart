import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/auto_backup/backup_folder_access.dart';
import 'package:soretoday/domain/export/auto_backup.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import '../../support/fake_backup_folder.dart';
import 'workout_harness.dart';

const _plain = <String, Object?>{};

/// Two sets of squats, then rows.
final _program = Program.fromJson({
  'id': 'p',
  'name': 'Two sets',
  'exercises': [
    {'id': 'squat', 'name': 'Squat'},
    {'id': 'row', 'name': 'Row'},
  ],
  'days': [
    {
      'id': 'd1',
      'name': 'Legs',
      'slots': [
        {
          'id': 's.squat',
          'exercise': 'squat',
          'sets': [_plain, _plain],
        },
        {
          'id': 's.row',
          'exercise': 'row',
          'sets': [_plain, _plain],
        },
      ],
    },
  ],
  'weeks': [_plain],
});

Map<String, Object?> _prefs({required bool backupOn}) => {
  AppPrefs.keyTimerEnabled: false,
  if (backupOn)
    AutoBackupSetup.key: const AutoBackupSetup(
      folder: BackupFolder(token: 'folder-1', name: 'iCloud'),
    ).toJson(),
};

void main() {
  testWidgets(
    'a backup is written when an exercise is done, not after every set',
    (tester) async {
      final folder = FakeBackupFolder();
      final h = WorkoutHarness(tester, program: _program);
      await h.open(
        prefs: _prefs(backupOn: true),
        overrides: [backupFolderAccessProvider.overrideWithValue(folder)],
      );

      await h.logSet('working-0', load: '100', count: '5');
      expect(folder.writes, isEmpty);

      // Called done before its last set: that counts as finishing it.
      await h.openMenuOf('Squat', 'Complete exercise');
      await tester.pumpAndSettle();
      expect(folder.writes, hasLength(1));
      expect(folder.writes.single.fileName, autoBackupFileName);

      // Rows, done by logging their last set.
      await h.logSet('working-0', load: '60', count: '8');
      expect(folder.writes, hasLength(1));
      await h.logSet('working-1', load: '60', count: '8');
      await tester.pumpAndSettle();
      expect(folder.writes, hasLength(2));
    },
  );

  testWidgets('with automatic backups off nothing is written', (tester) async {
    final folder = FakeBackupFolder();
    final h = WorkoutHarness(tester, program: _program);
    await h.open(
      prefs: _prefs(backupOn: false),
      overrides: [backupFolderAccessProvider.overrideWithValue(folder)],
    );

    await h.logSet('working-0', load: '100', count: '5');
    await h.logSet('working-1', load: '100', count: '5');
    await tester.pumpAndSettle();
    expect(folder.writes, isEmpty);
  });
}
