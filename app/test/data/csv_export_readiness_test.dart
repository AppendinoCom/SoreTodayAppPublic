import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/csv_export_service.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/wellness/wellness_repository.dart';
import 'package:soretoday/domain/export/csv_export.dart';
import 'package:soretoday/domain/export/wellness_csv.dart';
import 'package:soretoday/domain/import/csv_table.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/readiness_answer.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';

import '../support/test_database.dart';

// Made-up values only.
final _now = DateTime(2026, 12, 16, 9);
final _answered = CalendarDay(2026, 12, 15);
final _quiet = CalendarDay(2026, 12, 16);

void main() {
  test('the export reads each day\'s Readiness answer from its settings '
      'row into wellness.csv', () async {
    final db = testDatabase();
    addTearDown(db.close);
    for (final day in [_answered, _quiet]) {
      await WellnessRepository(db)
          .put(WellnessDay(day: day, steps: 5000), _now);
    }
    final settings = SettingsRepository(db);
    await settings.put(ReadinessAnswers.settingsKeyOf(_answered), {
      'level': 'lighter',
      'choice': 'hold',
      'band': 'low',
      'score': 27,
      'at': '2026-12-15T07:42:00Z',
    });
    // A malformed row is no answer.
    await settings.put(ReadinessAnswers.settingsKeyOf(_quiet), 'lighter');

    final input = await CsvExportService(
      db,
      ExerciseRepository(db),
      settings,
    ).read();
    expect(input.wellnessAnswers, {_answered: ReadinessChoice.hold});

    final file = buildCsvExport(input)
        .singleWhere((f) => f.name == wellnessFileName);
    final table = CsvTable.parse(file.text);
    final column = table.header.indexOf('readiness_answer');
    expect([for (final row in table.rows) row[column]], ['hold', '']);
  });
}
