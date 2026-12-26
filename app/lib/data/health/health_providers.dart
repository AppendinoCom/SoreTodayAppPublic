import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../domain/health/health_store.dart';
import '../../domain/heart_rate/lifter_zones.dart';
import '../../domain/settings/app_focus.dart';
import '../body_providers.dart';
import '../body_weight_providers.dart';
import '../cardio_providers.dart';
import '../gps_providers.dart';
import '../history_providers.dart';
import '../prefs_provider.dart';
import '../providers.dart';
import '../wellness/wellness_repository.dart';
import '../wellness/wellness_sync.dart';
import 'health_body_importer.dart';
import 'health_log.dart';
import 'health_sync.dart';
import 'health_workout_importer.dart';
import 'plugin_health_store.dart';

/// The phone's health store; a test puts a fake here.
final healthStoreProvider = Provider<HealthStore>((ref) => PluginHealthStore());

final healthLogProvider = Provider(
  (ref) => HealthLog(ref.watch(databaseProvider)),
);

/// Where the body read from the store is kept; the switch between keeping
/// it on the phone and syncing the weight (`HealthBodyStorage`).
final healthBodyStorageProvider = Provider<HealthBodyStorage>(
  (ref) => HealthBodyStorage.deviceOnly,
);

final healthBodyImporterProvider = Provider(
  (ref) => HealthBodyImporter(
    store: ref.watch(healthStoreProvider),
    log: ref.watch(healthLogProvider),
    samples: ref.watch(healthBodyRepositoryProvider),
    weighIns: ref.watch(bodyWeightRepositoryProvider),
    clock: ref.watch(clockProvider),
    storage: ref.watch(healthBodyStorageProvider),
  ),
);

final healthBodyAccessProvider = Provider(
  (ref) => HealthBodyAccess(
    store: ref.watch(healthStoreProvider),
    log: ref.watch(healthLogProvider),
    importer: ref.watch(healthBodyImporterProvider),
    samples: ref.watch(healthBodyRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Whether the body is read from the store, kept current.
final healthBodyReadingProvider = StreamProvider<HealthBodyReading>((
  ref,
) async* {
  ref.watch(dataEpochProvider);
  final access = ref.watch(healthBodyAccessProvider);
  yield await access.reading();
  await for (final _ in ref.watch(healthLogProvider).changes()) {
    yield await access.reading();
  }
});

final Provider<HealthSync> healthSyncProvider = Provider(
  (ref) => HealthSync(
    store: ref.watch(healthStoreProvider),
    log: ref.watch(healthLogProvider),
    history: ref.watch(historyRepositoryProvider),
    exercises: ref.watch(exerciseRepositoryProvider),
    bodyWeights: ref.watch(bodyWeightRepositoryProvider),
    measurements: ref.watch(bodyMeasurementRepositoryProvider),
    clock: ref.watch(clockProvider),
    bodyImporter: ref.watch(healthBodyImporterProvider),
    routes: (workoutId) async {
      final routes = ref.read(cardioRouteRepositoryProvider);
      return (await routes.ofWorkout(workoutId)).values.toList();
    },
    workoutImporter: HealthWorkoutImporter(
      store: ref.watch(healthStoreProvider),
      log: ref.watch(healthLogProvider),
      history: ref.watch(historyRepositoryProvider),
      workouts: ref.watch(workoutRepositoryProvider),
      exercises: ref.watch(exerciseRepositoryProvider),
      ensureExercise: (id) => ref.read(ensureLibraryExerciseProvider)(id),
      clock: ref.watch(clockProvider),
      newWorkoutId: () => const Uuid().v7(),
      heartZones: () async {
        final prefs = await ref.read(prefsProvider.future);
        final readiness = await ref.read(readinessInputsProvider.future);
        return liveZonesOfPrefs(
          prefs,
          resting: medianHeartRate(readiness.restingHeartRate.values),
          year: ref.read(clockProvider)().year,
        );
      },
    ),
  ),
);

/// Keeps the stored wellness days current from the health store.
final wellnessSyncProvider = Provider(
  (ref) => WellnessSync(
    store: ref.watch(healthStoreProvider),
    log: ref.watch(healthLogProvider),
    days: ref.watch(wellnessRepositoryProvider),
    clock: ref.watch(clockProvider),
    wellnessOn: () async =>
        (await ref.read(prefsProvider.future)).wellnessActive,
  ),
);

/// Whether the lifter was asked for the sleep and heart data of Wellness
/// on this phone, kept current. Apple Health never says what was granted.
final wellnessAccessAskedProvider = StreamProvider<bool>((ref) async* {
  ref.watch(dataEpochProvider);
  final log = ref.watch(healthLogProvider);
  Future<bool> asked() async =>
      await log.since(HealthRecordKind.wellnessAccess) != null;
  yield await asked();
  await for (final _ in log.changes()) {
    yield await asked();
  }
});

/// The ids of workouts that came in from the health store, kept current.
final importedWorkoutIdsProvider = StreamProvider<Set<String>>((ref) async* {
  ref.watch(dataEpochProvider);
  final log = ref.watch(healthLogProvider);
  yield await log.refs(HealthRecordKind.workoutImported);
  await for (final _ in log.changes()) {
    yield await log.refs(HealthRecordKind.workoutImported);
  }
});

/// Whether the health integration is on, kept current.
final healthEnabledProvider = StreamProvider<bool>((ref) async* {
  ref.watch(dataEpochProvider);
  final log = ref.watch(healthLogProvider);
  yield await log.enabledSince() != null;
  await for (final _ in log.changes()) {
    yield await log.enabledSince() != null;
  }
});

/// Whether the wellness days were read back in full, kept current: the
/// closing page of the first start shows the read until then.
final wellnessBackfilledProvider = StreamProvider<bool>((ref) async* {
  ref.watch(dataEpochProvider);
  final log = ref.watch(healthLogProvider);
  Future<bool> done() async =>
      await log.since(HealthRecordKind.wellnessBackfilled) != null;
  yield await done();
  await for (final _ in log.changes()) {
    yield await done();
  }
});

/// Whether this device has a health store to connect to.
final healthAvailabilityProvider = FutureProvider<HealthAvailability>(
  (ref) => ref.watch(healthStoreProvider).availability(),
);

/// Resting heart rate and sleep of the last days from the health store,
/// for the recovery model to use later. Empty while the integration is off.
final readinessInputsProvider = FutureProvider<ReadinessInputs>((ref) async {
  if (!(await ref.watch(healthEnabledProvider.future))) {
    return const ReadinessInputs();
  }
  return ref.watch(healthSyncProvider).readiness();
});

/// The Settings switch of the health integration.
final healthSwitchProvider = Provider((ref) => HealthSwitch(ref));

class HealthSwitch {
  HealthSwitch(this._ref);

  final Ref _ref;

  /// Turns the integration on: asks for access first and stays off when
  /// the store is missing or the request fails. `true` when it is on.
  /// Sleep and heart data are asked for only while Wellness is on
  /// (docs/WELLNESS.md §1.6); turned on later, Wellness asks with its
  /// *Allow sleep and heart data* row. In Wellness focus only reads are
  /// asked for (docs/APP_FOCUS.md decision 7); the sync asks for the
  /// writes once, when there is first something to write.
  Future<bool> turnOn() async {
    final store = _ref.read(healthStoreProvider);
    if (await store.availability() != HealthAvailability.available) {
      return false;
    }
    final prefs = await _ref.read(prefsProvider.future);
    final wellness = prefs.wellnessActive;
    final writes = healthWritesAskedOnConnect(prefs.focus);
    if (!await store.requestAccess(wellness: wellness, writes: writes)) {
      return false;
    }
    final now = _ref.read(clockProvider)();
    final log = _ref.read(healthLogProvider);
    await log.enable(now);
    if (writes) {
      await log.forget(HealthRecordKind.readOnly);
    } else {
      await log.mark(HealthRecordKind.readOnly, 'on', now);
    }
    // The switch reads the body too.
    await log.mark(HealthRecordKind.bodyReading, 'on', now);
    // The request took the sleep and heart data of Wellness with it.
    if (wellness) await _wellnessAsked(now);
    await _ref.read(healthSyncProvider).run();
    await _ref.read(wellnessSyncProvider).refresh();
    return true;
  }

  /// For a lifter who turned the integration on before Wellness read sleep
  /// and heart data: asks for them, then reads the days back. The question
  /// counts as asked whatever the answer, since Apple Health never says;
  /// `false` only when there is no store to ask.
  Future<bool> allowWellness() async {
    final store = _ref.read(healthStoreProvider);
    if (await store.availability() != HealthAvailability.available) {
      return false;
    }
    await store.requestWellnessAccess();
    await _wellnessAsked(_ref.read(clockProvider)());
    await _ref.read(wellnessSyncProvider).refresh();
    return true;
  }

  /// Marks the question asked; the next pass reads the days back in full.
  Future<void> _wellnessAsked(DateTime now) async {
    final log = _ref.read(healthLogProvider);
    await log.mark(HealthRecordKind.wellnessAccess, 'on', now);
    await log.forget(HealthRecordKind.wellnessBackfilled);
  }

  /// Turns the integration off, and stops reading the body.
  Future<void> turnOff() async {
    await _ref.read(healthLogProvider).disable();
    // Turned on again, the focus of that moment decides what is asked.
    await _ref.read(healthLogProvider).forget(HealthRecordKind.readOnly);
    await _ref.read(healthBodyAccessProvider).disconnect();
  }
}

/// Runs the health sync now, whenever a workout, weigh-in or measurement
/// changes and whenever the app comes back to the front (a run recorded
/// meanwhile comes in), while the integration is on. The wellness days are
/// read after it at the start, once the first frame is drawn, and on every
/// return to the front; not on every change of the log, as they read days
/// of heart rate.
void keepHealthCurrent(ProviderContainer container) {
  Future<void> run() => container.read(healthSyncProvider).run();
  void runWithWellness() => unawaited(
    run().whenComplete(() => container.read(wellnessSyncProvider).refresh()),
  );
  // Lives as long as the app.
  AppLifecycleListener(onResume: runWithWellness);
  container
    ..listen(trainingLogProvider, (_, _) => run())
    // Typed weigh-ins only: what came from the store does not go back.
    ..listen(typedWeighInsProvider, (_, _) => run())
    ..listen(measurementsProvider, (_, _) => run());
  WidgetsBinding.instance.addPostFrameCallback((_) => runWithWellness());
  run();
}
