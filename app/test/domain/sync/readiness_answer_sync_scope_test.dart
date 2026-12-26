import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/sync/sync_collection.dart';
import 'package:soretoday/domain/sync/sync_scope.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/readiness_answer.dart';

void main() {
  test('the day\'s Readiness answer syncs as a settings row, also its '
      'deletion (READINESS_PLAN.md §11.8)', () {
    final key = ReadinessAnswers.settingsKeyOf(CalendarDay(2026, 12, 15));
    expect(isSyncedRow(SyncCollection.settings, key, {'value': {}}), isTrue);
    expect(isSyncedRow(SyncCollection.settings, key, null), isTrue);
  });
}
