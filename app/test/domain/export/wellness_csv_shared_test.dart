import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/export/csv_format.dart';
import 'package:soretoday/domain/export/wellness_csv.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/readiness_answer.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';

/// The case the API is held to as well
/// (`api/src/engine/export/wellness-csv.shared.test.ts`), so the file of
/// the web and the app's is the same.
void main() {
  final shared = jsonDecode(
    File('../fixtures/wellness-csv.json').readAsStringSync(),
  ) as Map<String, Object?>;
  List<(CalendarDay, Map<String, Object?>)> rows(String key) => [
    for (final row in (shared[key]! as List).cast<Map<String, Object?>>())
      (
        CalendarDay.tryParse(row['day']! as String)!,
        row['document']! as Map<String, Object?>,
      ),
  ];
  Map<CalendarDay, int> scores(String name) => {
    for (final MapEntry(:key, :value)
        in (shared['scores']! as Map<String, Object?>).entries)
      if ((value! as Map)[name] case final int score)
        CalendarDay.tryParse(key)!: score,
  };

  test('has one row a day with a value or a check-in, oldest first', () {
    final text = wellnessCsv(
      [
        for (final (day, document) in rows('days'))
          if (WellnessDay.fromJson(day, document) case final stored
              when stored.hasData)
            stored,
      ],
      scores('strain'),
      checkIns: [
        for (final (day, document) in rows('checkIns'))
          ?CheckIn.fromJson(day, document),
      ],
      sleep: scores('sleep'),
      readiness: scores('readiness'),
      choices: {
        for (final MapEntry(:key, :value)
            in (shared['answers']! as Map<String, Object?>).entries)
          CalendarDay.tryParse(key)!: ReadinessChoice.values.byName(
            value! as String,
          ),
      },
    )!;
    final records = text.substring(csvByteOrderMark.length).split(csvLineEnd);
    expect(records.removeLast(), isEmpty);
    expect(records, shared['records']);
  });
}
