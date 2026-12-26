import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/check_in_rules.dart';

import '../../support/shared_answers.dart';
import '../../support/shared_sheets.dart';

/// The cases the API and the web read too (`fixtures/check-in-rules.json`).
void main() {
  final shared = sharedFixture('check-in-rules');
  testSharedCases('check-in-rules', shared, (json) {
    final checkIn = CheckIn.fromJson(CalendarDay(2026, 12, 23), {
      ...json['answers']! as Map<String, Object?>,
      'answeredAt': '2026-12-23T07:00:00.000Z',
    })!;
    return {
      'problems': [for (final each in checkInProblems(checkIn)) each.name],
      'confirm': nightNeedsConfirming(checkIn),
    };
  });
}
