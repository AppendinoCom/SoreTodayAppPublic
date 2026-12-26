import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/body_measurement_repository.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/domain/body/measurement.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import '../support/test_database.dart';

void main() {
  late AppDatabase db;
  late BodyMeasurementRepository repository;
  final day = CalendarDay(2026, 12, 8);

  setUp(() {
    db = testDatabase();
    repository = BodyMeasurementRepository(db);
  });
  tearDown(() => db.close());

  test('one of each kind a day: a new one on that day replaces it', () async {
    await repository.saveAll([
      Measurement(id: 'a', day: day, kind: MeasurementKind.waist, value: 85),
      Measurement(id: 'b', day: day, kind: MeasurementKind.hips, value: 98),
    ]);
    await repository.save(
      Measurement(id: 'c', day: day, kind: MeasurementKind.waist, value: 84),
    );
    final all = await repository.all();
    expect({for (final m in all) m.id: m.value}, {'b': 98, 'c': 84});
  });

  test('an edit keeps its id; delete takes it away', () async {
    final m = Measurement(
      id: 'a',
      day: day,
      kind: MeasurementKind.neck,
      value: 38,
    );
    await repository.save(m);
    await repository.save(m.copyWith(value: 38.5, day: day.addDays(-1)));
    expect((await repository.all()).single.value, 38.5);
    await repository.delete('a');
    expect(await repository.all(), isEmpty);
  });

  test('rows of a kind this app does not know are left out', () async {
    await db.customStatement(
      "INSERT INTO body_measurements VALUES ('x', '2026-12-08', 'wrist', 17)",
    );
    expect(await repository.all(), isEmpty);
  });
}
