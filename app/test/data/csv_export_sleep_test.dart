import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/csv_export_service.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/wellness/check_in_repository.dart';
import 'package:soretoday/data/wellness/wellness_repository.dart';
import 'package:soretoday/domain/export/wellness_csv.dart';
import 'package:soretoday/domain/import/csv_table.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';

import '../support/test_database.dart';

final _now = DateTime(2026, 12, 16, 9);
final _measuredDay = CalendarDay(2026, 12, 15);
final _loggedDay = CalendarDay(2026, 12, 16);

void main() {
  test('wellness.csv carries the Sleep score calculated at export', () async {
    final db = testDatabase();
    addTearDown(db.close);
    await WellnessRepository(db).put(
      WellnessDay(
        day: _measuredDay,
        sleep: NightSleep(
          start: DateTime(2026, 12, 14, 23, 24),
          end: DateTime(2026, 12, 15, 7, 14),
          asleepFrom: DateTime(2026, 12, 14, 23, 24),
          asleepTo: DateTime(2026, 12, 15, 7, 14),
          asleepMinutes: 432,
          inBedMinutes: 470,
          awakeMinutes: 38,
          awakenings: 2,
          hasStages: true,
          deepMinutes: 62,
          remMinutes: 95,
          lightMinutes: 275,
        ),
      ),
      _now,
    );
    await CheckInRepository(db).save(
      CheckIn(
        day: _loggedDay,
        soreness: 2,
        rested: 4,
        stress: 2,
        answeredAt: _now,
        bedtime: const ClockTime(23, 0),
        wakeTime: const ClockTime(6, 0),
        sleepQuality: 4,
      ),
    );
    final input = await CsvExportService(
      db,
      ExerciseRepository(db),
      SettingsRepository(db),
    ).read();
    // Measured: no day heart rate and no earlier nights drop the dip and
    // bedtime; no birth year puts the deep target at 13 %: 87.5 → 87.
    // Logged: the 48 min short the night before add 12 min to 480, so
    // D = (420 / 492)^1.6, Q 0.75, C 0.8: 77.4 → 77.
    expect(input.wellnessSleep, {_measuredDay: 87, _loggedDay: 77});
    // Readiness needs a heart part or the Body part: only the day with a
    // check-in has one; Sleep alone gives none (§3.1).
    expect(input.wellnessReadiness.keys, [_loggedDay]);

    final table = CsvTable.parse(
      wellnessCsv(
        input.wellnessDays,
        input.wellnessStrain,
        checkIns: input.wellnessCheckIns,
        sleep: input.wellnessSleep,
      )!,
    );
    final column = table.header.indexOf('sleep_score');
    expect(column, WellnessColumns.all.indexOf('readiness') - 1);
    expect([for (final row in table.rows) row[column]], ['87', '77']);
  });
}
