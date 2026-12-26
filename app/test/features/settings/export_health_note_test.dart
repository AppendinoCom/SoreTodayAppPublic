import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/wellness/check_in_repository.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';

import '../../support/test_database.dart';
import 'settings_harness.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Finder note() => find.textContaining(
    'The file holds your health data: sleep, heart, check-ins and Readiness.',
  );

  testWidgets('no wellness data stored: the export says nothing of it', (
    tester,
  ) async {
    final harness = SettingsHarness(tester, db);
    await harness.pump();
    await harness.reveal(find.byKey(const ValueKey('data_export')));
    expect(note(), findsNothing);
  });

  testWidgets('only check-ins stored: the export still says it holds '
      'health data', (tester) async {
    await CheckInRepository(db).save(
      CheckIn(
        day: CalendarDay(2026, 12, 5),
        soreness: 2,
        rested: 4,
        stress: 3,
        answeredAt: DateTime.utc(2026, 12, 5, 7),
      ),
    );
    final harness = SettingsHarness(tester, db);
    await harness.pump();
    await harness.reveal(find.byKey(const ValueKey('data_export')));
    expect(note(), findsWidgets);
  });
}
