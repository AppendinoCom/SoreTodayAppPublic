import '../../domain/body_weight/body_weight.dart';
import '../../domain/health/health_body.dart';
import '../../domain/health/health_store.dart';
import '../body_weight_repository.dart';
import 'health_body_repository.dart';
import 'health_log.dart';

/// Where the body read from the health store is kept; [deviceOnly] in this
/// version.
enum HealthBodyStorage {
  /// On this phone only: never sent to the account, the API or MCP. The
  /// trend is there on this phone and nowhere else.
  deviceOnly,

  /// A day's weight from the store is also copied into the weigh-ins, which
  /// sync to the account like typed ones (id `health:…`, so it is never
  /// written back to the store and gives way to a typed weigh-in). Body fat
  /// and lean mass stay on the phone either way.
  syncWeight,
}

/// Reads weight, body fat and lean mass from the health store into the
/// device's copy: all of its history the first time, then from a while
/// before the last read. Runs only after the lifter chose to read the
/// body from the store ([HealthRecordKind.bodyReading]).
class HealthBodyImporter {
  HealthBodyImporter({
    required this.store,
    required this.log,
    required this.samples,
    required this.weighIns,
    required this.clock,
    this.storage = HealthBodyStorage.deviceOnly,
  });

  final HealthStore store;
  final HealthLog log;
  final HealthBodyRepository samples;
  final BodyWeightRepository weighIns;
  final DateTime Function() clock;
  final HealthBodyStorage storage;

  Future<BodyImportResult>? _running;

  /// One read; a call while one runs waits for it. [full] reads all of the
  /// store's history again, as the first read did.
  Future<BodyImportResult> run({bool full = false}) =>
      _running ??= _run(full).whenComplete(() => _running = null);

  Future<BodyImportResult> _run(bool full) async {
    if (await log.since(HealthRecordKind.bodyReading) == null) {
      return const BodyImportResult(BodyImportOutcome.off);
    }
    if (await store.availability() != HealthAvailability.available) {
      return const BodyImportResult(BodyImportOutcome.failed);
    }
    final now = clock();
    final from = full
        ? firstBodyImport
        : bodyImportFrom(await log.since(HealthRecordKind.bodyImported));
    final fetched = await store.bodySamples(from, now);
    if (fetched == null) {
      return const BodyImportResult(BodyImportOutcome.failed);
    }
    await log.mark(HealthRecordKind.bodyChecked, 'on', now);
    // Nothing back is no access or a failed read as often as no data:
    // it removes nothing, and the next read starts as far back again.
    if (fetched.isEmpty) {
      return const BodyImportResult(BodyImportOutcome.nothingNew);
    }
    final stored = await samples.idsSince(from);
    final plan = planBodyImport(fetched, storedInSpan: stored);
    await samples.apply(plan);
    if (storage == HealthBodyStorage.syncWeight) await _copyWeights(plan);
    await log.mark(HealthRecordKind.bodyImported, 'on', now);
    final added = plan.keep.where((s) => !stored.contains(s.sampleId)).length;
    return BodyImportResult(
      added == 0 && plan.remove.isEmpty
          ? BodyImportOutcome.nothingNew
          : BodyImportOutcome.updated,
      added: added,
      removed: plan.remove.length,
    );
  }

  /// [HealthBodyStorage.syncWeight]: each day's weight from the store as a
  /// weigh-in, on days the lifter typed none.
  Future<void> _copyWeights(BodyImportPlan plan) async {
    for (final id in plan.remove) {
      await weighIns.delete(healthWeighInId(id));
    }
    final typed = await weighIns.all();
    final byId = {for (final w in typed) w.id: w};
    final taken = {
      for (final w in typed)
        if (!w.isFromHealth) w.day,
    };
    final days = firstOfEachDay(await samples.all(), HealthBodyMetric.weight);
    for (final MapEntry(key: day, value: sample) in days.entries) {
      if (taken.contains(day)) continue;
      final id = healthWeighInId(sample.sampleId);
      final kilograms = (sample.value * 100).round() / 100;
      if (byId[id]?.kilograms == kilograms) continue;
      // Logged first: a copy of the store never goes back to it.
      await log.mark(HealthRecordKind.weightWritten, id, clock());
      await weighIns.save(
        WeighIn(
          id: id,
          day: day,
          kilograms: kilograms,
          source: WeighInSource.health,
        ),
      );
    }
  }
}

/// How one read of the body from the store went.
enum BodyImportOutcome {
  /// The lifter has not chosen to read the body; nothing was read.
  off,

  /// The store could not be read (missing, an error, the phone locked).
  failed,

  /// The store answered with nothing new.
  nothingNew,

  /// New samples came in, or samples deleted in the store went.
  updated,
}

/// [BodyImportOutcome] with how many samples came and went.
class BodyImportResult {
  const BodyImportResult(this.outcome, {this.added = 0, this.removed = 0});

  final BodyImportOutcome outcome;
  final int added;
  final int removed;
}

/// What the Body page knows of reading the body from the store.
enum HealthBodyReading {
  /// No store on this device.
  unavailable,

  /// Health Connect must be installed or updated first.
  needsInstall,

  /// The lifter has not chosen to read it yet.
  off,

  /// Read since the lifter chose to.
  on,
}

/// Connects the Body page to the store: asks to read the body only and
/// reads it at once.
class HealthBodyAccess {
  HealthBodyAccess({
    required this.store,
    required this.log,
    required this.importer,
    required this.samples,
    required this.clock,
  });

  final HealthStore store;
  final HealthLog log;
  final HealthBodyImporter importer;
  final HealthBodyRepository samples;
  final DateTime Function() clock;

  Future<HealthBodyReading> reading() async {
    switch (await store.availability()) {
      case HealthAvailability.unavailable:
        return HealthBodyReading.unavailable;
      case HealthAvailability.needsInstall:
        return HealthBodyReading.needsInstall;
      case HealthAvailability.available:
        final since = await log.since(HealthRecordKind.bodyReading);
        return since == null ? HealthBodyReading.off : HealthBodyReading.on;
    }
  }

  /// Asks to read the body and reads it; `false` when the store is
  /// missing or the request did not go through. `true` says nothing of
  /// what the lifter allowed: Apple Health keeps that to itself.
  Future<bool> connect() async {
    if (await store.availability() != HealthAvailability.available) {
      return false;
    }
    if (!await store.requestBodyAccess()) return false;
    await log.mark(HealthRecordKind.bodyReading, 'on', clock());
    await importer.run();
    return true;
  }

  /// Stops reading and forgets what was read.
  Future<void> disconnect() async {
    await log.forget(HealthRecordKind.bodyReading);
    await log.forget(HealthRecordKind.bodyImported);
    await log.forget(HealthRecordKind.bodyChecked);
    await samples.clear();
  }
}
