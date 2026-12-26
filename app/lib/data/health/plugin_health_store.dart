import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

import '../../domain/health/health_body.dart';
import '../../domain/health/health_store.dart';
import '../../domain/model/workout.dart';
import 'health_access.dart';
import 'plugin_wellness_reads.dart';
import 'plugin_workout_types.dart';

export 'plugin_workout_types.dart' show activityTypeOf, isIndoor, workoutTypeOf;

const _sleepTypes = [
  HealthDataType.SLEEP_ASLEEP,
  HealthDataType.SLEEP_LIGHT,
  HealthDataType.SLEEP_DEEP,
  HealthDataType.SLEEP_REM,
];

final _access = healthAccess(android: Platform.isAndroid);

/// What the app reads, asked for alone in Wellness focus (decision 7):
/// [_access] with every write left out.
final _readAccess = <HealthDataType, HealthDataAccess>{
  for (final type in _access.keys)
    if (_access[type] != HealthDataAccess.WRITE) type: HealthDataAccess.READ,
};

/// The body types read from the store, by what they mean here.
const _bodyTypes = <HealthDataType, HealthBodyMetric>{
  HealthDataType.WEIGHT: HealthBodyMetric.weight,
  HealthDataType.BODY_FAT_PERCENTAGE: HealthBodyMetric.bodyFat,
  HealthDataType.LEAN_BODY_MASS: HealthBodyMetric.leanMass,
};

/// [HealthStore] over the `health` plugin: Apple Health on iOS, Health
/// Connect on Android. A failed write or access request reads as refused; a
/// failed read as `null` where [HealthStore] tells failure from nothing.
class PluginHealthStore implements HealthStore {
  PluginHealthStore([Health? health]) : _health = health ?? Health();

  final Health _health;
  late final _wellness = PluginWellnessReads(_health);
  Future<void>? _configured;

  Future<void> _ready() => _configured ??= _health.configure();

  @override
  String get origin =>
      Platform.isAndroid ? importedFromHealthConnect : importedFromAppleHealth;

  Future<T> _safely<T>(T fallback, Future<T> Function() call) async {
    try {
      await _ready();
      return await call();
    } catch (error) {
      // The type only: a message could carry a health value.
      debugPrint('Health store call failed: ${error.runtimeType}');
      return fallback;
    }
  }

  /// [call]'s answer, or `null` when the store could not be read. The
  /// plugin throws on a real failure only (locked phone, store busy or
  /// unavailable, quota, a background read without background access); a
  /// refused read permission gives the app's own records, no error. A type
  /// this device or OS version lacks reads as [empty].
  Future<T?> _read<T>(T empty, Future<T> Function() call) async {
    try {
      await _ready();
      return await call();
    } on HealthException catch (error) {
      if (error.errorCode == HealthErrorCode.notSupported) return empty;
      // The code only: a message could carry a health value.
      debugPrint('Health store read failed: ${error.errorCode.name}');
      return null;
    } catch (error) {
      debugPrint('Health store read failed: ${error.runtimeType}');
      return null;
    }
  }

  @override
  Future<HealthAvailability> availability() async {
    if (!Platform.isIOS && !Platform.isAndroid) {
      return HealthAvailability.unavailable;
    }
    if (Platform.isIOS) return HealthAvailability.available;
    final status = await _safely(
      HealthConnectSdkStatus.sdkUnavailable,
      () async =>
          await _health.getHealthConnectSdkStatus() ??
          HealthConnectSdkStatus.sdkUnavailable,
    );
    return switch (status) {
      HealthConnectSdkStatus.sdkAvailable => HealthAvailability.available,
      HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired =>
        HealthAvailability.needsInstall,
      _ => HealthAvailability.unavailable,
    };
  }

  @override
  Future<bool> requestAccess({required bool wellness, bool writes = true}) =>
      _safely(false, () async {
        final extra = [
          if (wellness)
            for (final type in await _wellness.types())
              if (!_access.containsKey(type)) type,
        ];
        final own = writes ? _access : _readAccess;
        final asked = await _health.requestAuthorization(
          [...own.keys, ...extra],
          permissions: [
            ...own.values,
            for (final _ in extra) HealthDataAccess.READ,
          ],
        );
        if (asked && wellness) await _safely(null, _wellness.requestHistory);
        return asked;
      });

  @override
  Future<bool> requestWriteAccess() => _safely(false, () {
    final writes = {
      for (final MapEntry(:key, :value) in _access.entries)
        if (value != HealthDataAccess.READ) key: value,
    };
    return _health.requestAuthorization(
      writes.keys.toList(),
      permissions: writes.values.toList(),
    );
  });

  @override
  Future<bool> requestWellnessAccess() => _safely(false, () async {
    final types = [
      ...await _wellness.types(),
      // Read before, asked again in case they were refused then.
      HealthDataType.HEART_RATE,
      HealthDataType.RESTING_HEART_RATE,
    ];
    final asked = await _health.requestAuthorization(
      types,
      permissions: [for (final _ in types) HealthDataAccess.READ],
    );
    if (asked) await _safely(null, _wellness.requestHistory);
    return asked;
  });

  @override
  Future<bool> requestBodyAccess() => _safely(
    false,
    () => _health.requestAuthorization(
      _bodyTypes.keys.toList(),
      permissions: [for (final _ in _bodyTypes.keys) HealthDataAccess.READ],
    ),
  );

  @override
  Future<bool> writeWorkout(HealthWorkout workout) {
    if (workout.route.length < 2) {
      return _safely(
        false,
        () => _health.writeWorkoutData(
          activityType: activityTypeOf(workout.type),
          start: workout.start,
          end: workout.end,
          title: workout.title,
          totalEnergyBurned: workout.kilocalories,
          totalDistance: workout.meters,
          clientRecordId: workout.id,
          recordingMethod: RecordingMethod.manual,
        ),
      );
    }
    return _safely(false, () async {
      final uuid = await _health.writeWorkoutDataUUID(
        activityType: activityTypeOf(workout.type),
        start: workout.start,
        end: workout.end,
        title: workout.title,
        totalEnergyBurned: workout.kilocalories,
        totalDistance: workout.meters,
        clientRecordId: workout.id,
        recordingMethod: RecordingMethod.active,
      );
      if (uuid == null || uuid.isEmpty) return false;
      await _safely(null, () => _writeRoute(uuid, workout.route));
      return true;
    });
  }

  /// The route goes with the workout written as [uuid]; a route the store
  /// refuses (no permission for routes) leaves the workout as it is.
  Future<void> _writeRoute(String uuid, List<HealthRoutePoint> route) async {
    final builder = await _health.startWorkoutRoute();
    try {
      for (var i = 0; i < route.length; i += 500) {
        await _health.insertWorkoutRouteData(
          builderId: builder,
          locations: [
            for (final point in route.skip(i).take(500))
              WorkoutRouteLocation(
                latitude: point.latitude,
                longitude: point.longitude,
                timestamp: point.time,
                altitude: point.altitude,
              ),
          ],
        );
      }
      await _health.finishWorkoutRoute(builderId: builder, workoutUuid: uuid);
    } catch (_) {
      await _health.discardWorkoutRoute(builder);
      rethrow;
    }
  }

  @override
  Future<bool> writeBodyWeight(DateTime at, double kilograms) => _safely(
    false,
    () => _health.writeHealthData(
      value: kilograms,
      type: HealthDataType.WEIGHT,
      startTime: at,
      recordingMethod: RecordingMethod.manual,
    ),
  );

  @override
  Future<bool> writeBodyFat(DateTime at, double percent) => _safely(
    false,
    () => _health.writeHealthData(
      // HealthKit takes a fraction, Health Connect a percentage.
      value: Platform.isIOS ? percent / 100 : percent,
      type: HealthDataType.BODY_FAT_PERCENTAGE,
      startTime: at,
      recordingMethod: RecordingMethod.manual,
    ),
  );

  @override
  Future<List<HealthBodySample>?> bodySamples(DateTime from, DateTime to) =>
      _safely(null, () async {
        final points = await _health.getHealthDataFromTypes(
          types: _bodyTypes.keys.toList(),
          startTime: from,
          endTime: to,
        );
        return [
          for (final point in points)
            if ((_bodyTypes[point.type], point.value) case (
              final metric?,
              NumericHealthValue(:final numericValue),
            ))
              HealthBodySample(
                sampleId: point.uuid,
                metric: metric,
                at: point.dateFrom,
                value: metric == HealthBodyMetric.bodyFat
                    ? bodyFatPercentOf(numericValue.toDouble())
                    : numericValue.toDouble(),
                fromThisApp: isOwnHealthSource(point.sourceId),
                source: point.sourceName,
              ),
        ];
      });

  @override
  Future<List<HealthWorkoutSample>?> recordedWorkouts(
    DateTime from,
    DateTime to,
  ) => _read(const [], () async {
    final points = await _health.getHealthDataFromTypes(
      types: const [HealthDataType.WORKOUT],
      startTime: from,
      endTime: to,
    );
    return [
      for (final point in points)
        if (point.value case final WorkoutHealthValue value)
          HealthWorkoutSample(
            sampleId: point.uuid,
            type: workoutTypeOf(value.workoutActivityType),
            start: point.dateFrom,
            end: point.dateTo,
            meters: metersOf(value),
            fromThisApp: isOwnHealthSource(point.sourceId),
            indoor: isIndoor(value),
            climbMeters: value.elevationAscended?.round(),
          ),
    ];
  });

  @override
  Future<List<RestingHeartRate>?> restingHeartRates(
    DateTime from,
    DateTime to,
  ) => _read(const [], () async {
    final points = await _health.getHealthDataFromTypes(
      types: const [HealthDataType.RESTING_HEART_RATE],
      startTime: from,
      endTime: to,
    );
    return [
      for (final point in points)
        if (point.value case NumericHealthValue(:final numericValue))
          RestingHeartRate(point.dateFrom, numericValue.toDouble()),
    ];
  });

  @override
  Future<List<HeartRateSample>?> heartRates(DateTime from, DateTime to) =>
      _read(const [], () async {
        final points = await _health.getHealthDataFromTypes(
          types: const [HealthDataType.HEART_RATE],
          startTime: from,
          endTime: to,
        );
        return [
          for (final point in points)
            if (point.value case NumericHealthValue(:final numericValue))
              HeartRateSample(point.dateFrom, numericValue.toDouble()),
        ];
      });

  @override
  Future<List<SleepSpan>> sleep(DateTime from, DateTime to) =>
      _safely(const [], () async {
        final points = await _health.getHealthDataFromTypes(
          types: [
            for (final type in _sleepTypes)
              if (_health.isDataTypeAvailable(type)) type,
          ],
          startTime: from,
          endTime: to,
        );
        return [
          for (final point in points) SleepSpan(point.dateFrom, point.dateTo),
        ];
      });

  @override
  Future<List<SleepStageSample>?> sleepStages(DateTime from, DateTime to) =>
      _read(const [], () => _wellness.sleepStages(from, to));

  @override
  Future<List<HrvSample>?> heartRateVariability(DateTime from, DateTime to) =>
      _read(const [], () => _wellness.heartRateVariability(from, to));

  @override
  Future<List<HealthReading>?> respiratoryRates(DateTime from, DateTime to) =>
      _read(
        const [],
        () => _wellness.readings(HealthDataType.RESPIRATORY_RATE, from, to),
      );

  @override
  Future<List<HealthReading>?> bloodOxygen(DateTime from, DateTime to) => _read(
    const [],
    () => _wellness.readings(
      HealthDataType.BLOOD_OXYGEN,
      from,
      to,
      convert: oxygenPercentOf,
    ),
  );

  @override
  Future<List<TemperatureSample>?> sleepTemperatures(
    DateTime from,
    DateTime to,
  ) => _read(const [], () => _wellness.sleepTemperatures(from, to));

  @override
  Future<List<HealthReading>?> vo2Max(DateTime from, DateTime to) => _read(
    const [],
    () => _wellness.readings(HealthDataType.VO2_MAX, from, to),
  );

  @override
  Future<({double? total})?> activityTotal(
    ActivityTotal kind,
    DateTime from,
    DateTime to,
  ) => _read((total: null), () => _wellness.activityTotal(kind, from, to));
}
