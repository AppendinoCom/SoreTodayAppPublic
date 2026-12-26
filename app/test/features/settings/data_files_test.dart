import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/features/settings/data_files.dart';

void main() {
  test('the share sheet is told what kind of file it gets', () {
    expect(mimeTypeOf('/tmp/workouts.csv'), 'text/csv');
    expect(mimeTypeOf('/tmp/sore_today_csv_2026-12-08.ZIP'), 'application/zip');
    expect(mimeTypeOf('/tmp/sore-today-backup.json'), 'application/json');
  });
}
