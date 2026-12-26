import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/body_weight_repository.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/health/health_body_importer.dart';
import 'package:soretoday/data/health/health_body_repository.dart';
import 'package:soretoday/data/health/health_log.dart';
import 'package:soretoday/domain/body_weight/body_weight.dart';
import 'package:soretoday/domain/health/health_body.dart' show firstBodyImport;
import 'package:soretoday/domain/health/health_store.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import '../../support/fake_health_store.dart';
import '../../support/test_database.dart';

HealthBodySample _weight(String id, DateTime at, double kg) => HealthBodySample(
  sampleId: id,
  metric: HealthBodyMetric.weight,
  at: at,
  value: kg,
);

void main() {
  late AppDatabase db;
  late FakeHealthStore store;
  late HealthLog log;
  late HealthBodyRepository samples;
  late BodyWeightRepository weighIns;
  var now = DateTime(2026, 12, 10, 8);

  HealthBodyImporter importer([
    HealthBodyStorage storage = HealthBodyStorage.deviceOnly,
  ]) => HealthBodyImporter(
    store: store,
    log: log,
    samples: samples,
    weighIns: weighIns,
    clock: () => now,
    storage: storage,
  );

  HealthBodyAccess access() => HealthBodyAccess(
    store: store,
    log: log,
    importer: importer(),
    samples: samples,
    clock: () => now,
  );

  setUp(() {
    db = testDatabase();
    store = FakeHealthStore();
    log = HealthLog(db);
    samples = HealthBodyRepository(db);
    weighIns = BodyWeightRepository(db);
    now = DateTime(2026, 12, 10, 8);
  });
  tearDown(() => db.close());

  test('nothing is read before the lifter chooses to', () async {
    store.body.add(_weight('a', DateTime(2026, 12, 9, 7), 80));
    await importer().run();
    expect(store.bodyReads, 0);
    expect(await samples.all(), isEmpty);
  });

  test('connecting asks for the body only and reads all of it', () async {
    store.body.addAll([
      _weight('old', DateTime(2019, 3, 1, 7), 92),
      _weight('a', DateTime(2026, 12, 9, 7), 80),
      HealthBodySample(
        sampleId: 'lean',
        metric: HealthBodyMetric.leanMass,
        at: DateTime(2026, 12, 9, 7),
        value: 64,
      ),
    ]);
    expect(await access().connect(), isTrue);
    expect(store.bodyAccessAsks, 1);
    expect(store.accessAsks, 0);
    expect((await samples.all()).map((s) => s.sampleId), ['old', 'a', 'lean']);
    expect(await access().reading(), HealthBodyReading.on);
  });

  test('read again, a sample is kept once', () async {
    store.body.add(_weight('a', DateTime(2026, 12, 9, 7), 80));
    await access().connect();
    await importer().run();
    await importer().run();
    expect(await samples.all(), hasLength(1));
  });

  test('later reads start a while before the last one', () async {
    await access().connect();
    store.body.addAll([
      _weight('older', DateTime(2026, 9, 1, 7), 83),
      _weight('late', DateTime(2026, 12, 1, 7), 81),
    ]);
    // Nothing came the first time, so the next read starts at the
    // beginning again.
    await importer().run();
    expect(await samples.all(), hasLength(2));
    store.body.add(_weight('too-old', DateTime(2026, 6, 1, 7), 85));
    now = DateTime(2026, 12, 11, 8);
    await importer().run();
    // Older than the overlap: not read again.
    expect((await samples.all()).map((s) => s.sampleId), ['older', 'late']);
  });

  test('a sample deleted in the store goes here too', () async {
    store.body.addAll([
      _weight('a', DateTime(2026, 12, 8, 7), 80),
      _weight('b', DateTime(2026, 12, 9, 7), 79.8),
    ]);
    await access().connect();
    store.body.removeWhere((s) => s.sampleId == 'b');
    now = DateTime(2026, 12, 11, 8);
    await importer().run();
    expect((await samples.all()).map((s) => s.sampleId), ['a']);
  });

  test('an empty read (no access, a failed read) removes nothing', () async {
    store.body.add(_weight('a', DateTime(2026, 12, 9, 7), 80));
    await access().connect();
    store.body.clear();
    await importer().run();
    expect(await samples.all(), hasLength(1));
  });

  group('result of a read', () {
    test('new samples are counted, then nothing new', () async {
      store.body.add(_weight('a', DateTime(2026, 12, 8, 7), 80));
      await access().connect();
      store.body.add(_weight('b', DateTime(2026, 12, 10, 7), 79.9));
      final first = await importer().run();
      expect(first.outcome, BodyImportOutcome.updated);
      expect(first.added, 1);
      final second = await importer().run();
      expect(second.outcome, BodyImportOutcome.nothingNew);
    });

    test('a failed read says so and marks nothing as read', () async {
      store.body.add(_weight('a', DateTime(2026, 12, 8, 7), 80));
      await access().connect();
      final checked = await log.since(HealthRecordKind.bodyChecked);
      store.failBodyRead = true;
      now = DateTime(2026, 12, 10, 9);
      final result = await importer().run();
      expect(result.outcome, BodyImportOutcome.failed);
      expect(await log.since(HealthRecordKind.bodyChecked), checked);
      expect(await samples.all(), hasLength(1));
    });

    test('a read that answers empty still counts as a read', () async {
      store.body.add(_weight('a', DateTime(2026, 6, 8, 7), 80));
      await access().connect();
      now = DateTime(2026, 12, 20, 9);
      store.body.clear();
      final result = await importer().run();
      expect(result.outcome, BodyImportOutcome.nothingNew);
      expect((await log.since(HealthRecordKind.bodyChecked))!.toLocal(), now);
      expect(await samples.all(), hasLength(1));
    });

    test('before the lifter chooses, nothing is read', () async {
      expect((await importer().run()).outcome, BodyImportOutcome.off);
    });

    test('reading everything again starts at the beginning', () async {
      store.body.add(_weight('a', DateTime(2026, 12, 8, 7), 80));
      await access().connect();
      // Came in late from a scale with an old date, outside the overlap.
      store.body.add(_weight('old', DateTime(2024, 1, 2, 7), 88));
      await importer().run();
      expect(await samples.all(), hasLength(1));
      final result = await importer().run(full: true);
      expect(store.bodyReadFroms.last, firstBodyImport);
      expect(result.added, 1);
      expect(await samples.all(), hasLength(2));
    });
  });

  test('a denied or missing store is said honestly', () async {
    store.grant = false;
    expect(await access().connect(), isFalse);
    expect(await access().reading(), HealthBodyReading.off);
    store.state = HealthAvailability.unavailable;
    expect(await access().reading(), HealthBodyReading.unavailable);
    store.state = HealthAvailability.needsInstall;
    expect(await access().reading(), HealthBodyReading.needsInstall);
  });

  test('allowed but nothing there: on, with nothing read', () async {
    expect(await access().connect(), isTrue);
    expect(await access().reading(), HealthBodyReading.on);
    expect(await samples.all(), isEmpty);
  });

  test('stopping forgets what was read', () async {
    store.body.add(_weight('a', DateTime(2026, 12, 9, 7), 80));
    await access().connect();
    await access().disconnect();
    expect(await samples.all(), isEmpty);
    expect(await access().reading(), HealthBodyReading.off);
    expect(await log.since(HealthRecordKind.bodyImported), isNull);
  });

  test('device only: typed weigh-ins are never touched', () async {
    final typed = WeighIn(
      id: 'typed',
      day: CalendarDay(2026, 12, 9),
      kilograms: 79,
    );
    await weighIns.save(typed);
    store.body.add(_weight('a', DateTime(2026, 12, 9, 7), 80));
    await access().connect();
    final all = await weighIns.all();
    expect(all.map((w) => (w.id, w.kilograms)), [('typed', 79)]);
  });

  group('sync seam: weight copied to the weigh-ins', () {
    test('only on days without a typed one, never written back', () async {
      await weighIns.save(
        WeighIn(id: 'typed', day: CalendarDay(2026, 12, 9), kilograms: 79),
      );
      store.body.addAll([
        _weight('a', DateTime(2026, 12, 8, 7), 80.2),
        _weight('b', DateTime(2026, 12, 9, 7), 80),
      ]);
      await log.mark(HealthRecordKind.bodyReading, 'on', now);
      await importer(HealthBodyStorage.syncWeight).run();
      final all = await weighIns.all();
      expect(all.map((w) => (w.id, w.isFromHealth)), [
        ('health:a', true),
        ('typed', false),
      ]);
      expect(await log.refs(HealthRecordKind.weightWritten), {'health:a'});
    });

    test("a deleted sample's copy goes", () async {
      store.body.add(_weight('a', DateTime(2026, 12, 8, 7), 80.2));
      await log.mark(HealthRecordKind.bodyReading, 'on', now);
      await importer(HealthBodyStorage.syncWeight).run();
      store.body
        ..clear()
        ..add(_weight('c', DateTime(2026, 12, 9, 7), 80));
      await importer(HealthBodyStorage.syncWeight).run();
      expect((await weighIns.all()).map((w) => w.id), ['health:c']);
    });
  });
}
