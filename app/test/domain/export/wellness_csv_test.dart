import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/export/csv_export.dart';
import 'package:soretoday/domain/export/wellness_csv.dart';
import 'package:soretoday/domain/import/csv_table.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/readiness_answer.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';

final _night = WellnessDay(
  day: CalendarDay(2026, 12, 15),
  sleep: NightSleep(
    start: DateTime(2026, 12, 14, 23, 24),
    end: DateTime(2026, 12, 15, 7, 14),
    asleepFrom: DateTime(2026, 12, 14, 23, 40),
    asleepTo: DateTime(2026, 12, 15, 7, 10),
    asleepMinutes: 432,
    inBedMinutes: 470,
    awakeMinutes: 38,
    awakenings: 2,
    hasStages: true,
    deepMinutes: 62,
    remMinutes: 95,
    lightMinutes: 275,
    source: 'Watch',
  ),
  hrv: 53.4,
  hrvKind: HrvKind.sdnn,
  nightHr: 56,
  temperature: 0.12,
  temperatureKind: TemperatureKind.deviation,
  steps: 8412,
  activeEnergy: 612.4,
);

void main() {
  test('one row a day, oldest first, with the night, the values and '
      'the Strain', () {
    final text = wellnessCsv(
      [_night, WellnessDay(day: CalendarDay(2026, 12, 14), steps: 7950)],
      {CalendarDay(2026, 12, 15): 60},
      sleep: {CalendarDay(2026, 12, 15): 87},
      readiness: {CalendarDay(2026, 12, 15): 74},
    )!;
    final table = CsvTable.parse(text);
    expect(table.header, WellnessColumns.all);
    Map<String, String> row(int index) => {
      for (final name in WellnessColumns.all)
        name: table.rows[index][table.header.indexOf(name)],
    };
    expect(row(0)['date'], '2026-12-14');
    expect(row(0)['steps'], '7950');
    expect(row(0)['bedtime'], '');
    expect(row(0)['strain'], '');
    expect(row(0)['sleep_score'], '');
    expect(row(0)['readiness'], '');
    expect(row(1), containsPair('bedtime', '2026-12-14 23:24:00'));
    expect(row(1), containsPair('wake_time', '2026-12-15 07:14:00'));
    expect(row(1), containsPair('asleep_min', '432'));
    expect(row(1), containsPair('deep_min', '62'));
    expect(row(1), containsPair('awakenings', '2'));
    expect(row(1), containsPair('sleep_source', 'Watch'));
    expect(row(1), containsPair('hrv_ms', '53.4'));
    expect(row(1), containsPair('hrv_kind', 'sdnn'));
    expect(row(1), containsPair('temperature_c', '0.12'));
    expect(row(1), containsPair('temperature_kind', 'deviation'));
    expect(row(1), containsPair('active_energy_kcal', '612'));
    expect(row(1), containsPair('strain', '60'));
    expect(row(1), containsPair('sleep_score', '87'));
    expect(row(1), containsPair('readiness', '74'));
  });

  test('readiness_answer holds the day\'s choice, empty without one; an '
      'answer alone makes no row', () {
    final text = wellnessCsv(
      [_night, WellnessDay(day: CalendarDay(2026, 12, 14), steps: 7950)],
      const {},
      choices: {
        CalendarDay(2026, 12, 15): ReadinessChoice.lighter,
        CalendarDay(2026, 12, 10): ReadinessChoice.rest,
      },
    )!;
    final table = CsvTable.parse(text);
    expect(table.header.last, 'readiness_answer');
    final column = table.header.indexOf('readiness_answer');
    expect(
      [for (final row in table.rows) row[0]],
      ['2026-12-14', '2026-12-15'],
    );
    expect([for (final row in table.rows) row[column]], ['', 'lighter']);
  });

  test('no stored day: no file', () {
    expect(wellnessCsv(const [], const {}), isNull);
    final files = buildCsvExport(
      const CsvExportInput(workouts: [], exerciseNames: {}),
    );
    expect(files.map((f) => f.name), isNot(contains(wellnessFileName)));
  });

  test('stored days add wellness.csv to the export', () {
    final files = buildCsvExport(
      CsvExportInput(
        workouts: const [],
        exerciseNames: const {},
        wellnessDays: [_night],
      ),
    );
    expect(files.map((f) => f.name), [wellnessFileName]);
  });

  test('a check-in joins its day, and a day with only a check-in gets '
      'a row of its own', () {
    final text = wellnessCsv(
      [_night],
      {CalendarDay(2026, 12, 15): 60},
      checkIns: [
        CheckIn(
          day: CalendarDay(2026, 12, 15),
          soreness: 2,
          rested: 4,
          stress: 3,
          answeredAt: DateTime.utc(2026, 12, 15, 7, 30),
        ),
        CheckIn(
          day: CalendarDay(2026, 12, 16),
          soreness: 3,
          rested: 2,
          stress: 4,
          answeredAt: DateTime.utc(2026, 12, 16, 7, 30),
          bedtime: const ClockTime(23, 30),
          wakeTime: const ClockTime(6, 45),
          sleepQuality: 3,
          restingHr: 58,
          hrv: 41.5,
        ),
      ],
    )!;
    final table = CsvTable.parse(text);
    expect(table.header, WellnessColumns.all);
    expect(table.rows, hasLength(2));
    Map<String, String> row(int index) => {
      for (final name in WellnessColumns.all)
        name: table.rows[index][table.header.indexOf(name)],
    };
    expect(row(0), containsPair('checkin_soreness', '2'));
    expect(row(0), containsPair('checkin_rested', '4'));
    expect(row(0), containsPair('checkin_stress', '3'));
    expect(row(0), containsPair('checkin_bedtime', ''));
    expect(row(0), containsPair('asleep_min', '432'));
    expect(row(1), containsPair('date', '2026-12-16'));
    expect(row(1), containsPair('asleep_min', ''));
    expect(row(1), containsPair('checkin_bedtime', '23:30'));
    expect(row(1), containsPair('checkin_wake_time', '06:45'));
    expect(row(1), containsPair('checkin_sleep_quality', '3'));
    expect(row(1), containsPair('checkin_resting_hr_bpm', '58'));
    expect(row(1), containsPair('checkin_hrv_ms', '41.5'));
  });
}
