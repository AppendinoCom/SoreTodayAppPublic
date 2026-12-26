import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/export/app_backup.dart';
import 'package:soretoday/domain/export/backup_codec.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';

const _imported = Program(
  id: 'p',
  name: 'Imported',
  days: [Routine(id: 'd1', name: 'Day 1')],
);
const _edited = Program(
  id: 'p',
  name: 'Mine now',
  days: [Routine(id: 'd1', name: 'Push')],
);

AppBackup _backupOf(List<ProgramBackup> programs) =>
    AppBackup(exportedAt: DateTime.utc(2026, 12, 5), programs: programs);

ProgramBackup _roundTrip(ProgramBackup program) =>
    decodeBackup(encodeBackup(_backupOf([program]))).programs.single;

void main() {
  test('an edited program keeps the version it was imported as', () {
    final back = _roundTrip(
      const ProgramBackup(program: _edited, original: _imported),
    );
    expect(back.program.name, 'Mine now');
    expect(back.original?.name, 'Imported');
    expect(back.original?.days.single.name, 'Day 1');
  });

  test('an untouched import writes its original only once', () {
    final json = backupToJson(
      _backupOf([const ProgramBackup(program: _imported, original: _imported)]),
    );
    final program = (json['programs']! as List<Object?>).single!;
    expect((program as Map<String, Object?>).containsKey('original'), isFalse);
    expect(
      _roundTrip(const ProgramBackup(program: _imported)).original?.name,
      'Imported',
    );
  });

  test('a program the lifter made has no original after the trip', () {
    final back = _roundTrip(
      const ProgramBackup(program: _edited, hasOriginal: false),
    );
    expect(back.hasOriginal, isFalse);
    expect(back.original, isNull);
  });

  test('a backup from before originals restores the program as one', () {
    final json = backupToJson(
      _backupOf([const ProgramBackup(program: _edited)]),
    );
    final back = backupFromJson(json).programs.single;
    expect(back.hasOriginal, isTrue);
    expect(back.original?.name, 'Mine now');
  });
}
