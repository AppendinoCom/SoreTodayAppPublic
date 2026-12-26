import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/body_measurement_repository.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/health/health_log.dart';
import 'package:soretoday/domain/body/measurement.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import '../support/schema_v11.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = databaseOfSchema11();
  });
  tearDown(() => db.close());

  test('an older database gains measurements, photos and the health log '
      'with the step to schema 17', () async {
    final version = await db
        .customSelect('PRAGMA user_version')
        .getSingle()
        .then((row) => row.read<int>('user_version'));
    expect(version, db.schemaVersion);
    final measurements = BodyMeasurementRepository(db);
    await measurements.save(
      Measurement(
        id: 'm1',
        day: CalendarDay(2026, 12, 8),
        kind: MeasurementKind.waist,
        value: 84,
      ),
    );
    expect((await measurements.all()).single.value, 84);
    expect(await db.select(db.progressPhotos).get(), isEmpty);
    expect(await HealthLog(db).enabledSince(), isNull);
  });

  test('a measurement made after the upgrade waits in the outbox', () async {
    await BodyMeasurementRepository(db).save(
      Measurement(
        id: 'm1',
        day: CalendarDay(2026, 12, 8),
        kind: MeasurementKind.bodyFat,
        value: 18,
      ),
    );
    final outbox = await db
        .customSelect('SELECT collection, row_id FROM sync_outbox')
        .get();
    expect([
      for (final row in outbox)
        (row.read<String>('collection'), row.read<String>('row_id')),
    ], contains(('body_measurements', 'm1')));
  });
}
