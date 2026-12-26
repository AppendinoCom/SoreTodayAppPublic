import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/wellness/check_in_repository.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';

import '../../support/test_database.dart';

final _day = CalendarDay(2026, 12, 16);

CheckIn _checkIn(CalendarDay day, {int soreness = 2, int minute = 20}) =>
    CheckIn(
      day: day,
      soreness: soreness,
      rested: 4,
      stress: 2,
      answeredAt: DateTime.utc(2026, 12, 16, 7, minute),
      bedtime: const ClockTime(23, 0),
      wakeTime: const ClockTime(6, 0),
      sleepQuality: 4,
    );

void main() {
  late AppDatabase db;
  late CheckInRepository checkIns;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = testDatabase();
    checkIns = CheckInRepository(db);
  });
  tearDown(() => db.close());

  test('a day without a check-in has none', () async {
    expect(await checkIns.forDay(_day), isNull);
    expect(await checkIns.all(), isEmpty);
  });

  test('one check-in a day: saving again changes it', () async {
    await checkIns.save(_checkIn(_day));
    await checkIns.save(_checkIn(_day, soreness: 3, minute: 40));
    final stored = await checkIns.forDay(_day);
    expect(stored!.soreness, 3);
    expect(stored.answeredAt, DateTime.utc(2026, 12, 16, 7, 40));
    expect(stored.nightLength, 420);
    expect((await checkIns.all()).length, 1);
  });

  test('all come oldest first, and deleting removes every one', () async {
    await checkIns.save(_checkIn(_day));
    await checkIns.save(_checkIn(_day.addDays(-2)));
    expect(
      [for (final c in await checkIns.all()) c.day],
      [_day.addDays(-2), _day],
    );
    await checkIns.deleteAll();
    expect(await checkIns.all(), isEmpty);
  });

  test('a broken row is skipped, not a failure', () async {
    await checkIns.save(_checkIn(_day));
    await db.customStatement(
      'INSERT INTO wellness_check_ins (id, document, updated_at) '
      "VALUES ('2026-12-15', 'not json', '2026-12-15T07:00:00.000Z')",
    );
    expect((await checkIns.all()).single.day, _day);
  });

  test('a restore overwrites the same day and keeps the others', () async {
    await checkIns.save(_checkIn(_day));
    await checkIns.save(_checkIn(_day.addDays(-1)));
    await checkIns.restoreAll([_checkIn(_day, soreness: 5)]);
    expect((await checkIns.forDay(_day))!.soreness, 5);
    expect((await checkIns.all()).length, 2);
  });
}
