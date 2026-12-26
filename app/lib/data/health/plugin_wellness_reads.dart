import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

import '../../domain/health/wellness_samples.dart';
import 'health_access.dart';

/// The sleep types read, by the stage each one stands for. Each platform
/// has some of them (`Health.isDataTypeAvailable`).
const _sleepStages = <HealthDataType, SleepStage>{
  HealthDataType.SLEEP_ASLEEP: SleepStage.asleep,
  HealthDataType.SLEEP_LIGHT: SleepStage.light,
  HealthDataType.SLEEP_DEEP: SleepStage.deep,
  HealthDataType.SLEEP_REM: SleepStage.rem,
  HealthDataType.SLEEP_AWAKE: SleepStage.awake,
  // Health Connect: awake in bed, and up during the night.
  HealthDataType.SLEEP_AWAKE_IN_BED: SleepStage.awake,
  HealthDataType.SLEEP_OUT_OF_BED: SleepStage.awake,
  // Apple Health only.
  HealthDataType.SLEEP_IN_BED: SleepStage.inBed,
  // Health Connect only: the session around the stages, the only sample of
  // an app that writes no stages.
  HealthDataType.SLEEP_SESSION: SleepStage.session,
};

/// The Wellness reads of [Health]: Apple Health on iOS, Health Connect on
/// Android. Every read may throw; the store wraps them so a failure reads
/// as nothing there.
class PluginWellnessReads {
  PluginWellnessReads(this._health);

  final Health _health;

  /// The Wellness types this device can read: the sleep stages, heart
  /// rate variability of its platform, breathing, blood oxygen, steps,
  /// active energy, VO₂ max and the night's temperature where the system
  /// has it.
  Future<List<HealthDataType>> types() async => [
    for (final type in [..._sleepStages.keys, ...wellnessSignalTypes])
      if (_health.isDataTypeAvailable(type)) type,
    ?await _temperatureType(),
  ];

  /// Apple's wrist temperature (iOS 16 and later), or Health Connect's skin
  /// temperature where the system has it; `null` without one.
  Future<HealthDataType?> _temperatureType() async {
    if (Platform.isIOS) {
      return iosMajorVersion(Platform.operatingSystemVersion) >= 16
          ? HealthDataType.SLEEP_WRIST_TEMPERATURE
          : null;
    }
    if (Platform.isAndroid && await _health.isSkinTemperatureAvailable()) {
      return HealthDataType.SKIN_TEMPERATURE;
    }
    return null;
  }

  /// Asks to read Health Connect's history older than 30 days, where the
  /// system has the permission. Apple Health has no such limit.
  Future<void> requestHistory() async {
    if (!Platform.isAndroid) return;
    if (!await _health.isHealthDataHistoryAvailable()) return;
    if (await _health.isHealthDataHistoryAuthorized()) return;
    await _health.requestHealthDataHistoryAuthorization();
  }

  Future<List<HealthDataPoint>> _read(
    List<HealthDataType> types,
    DateTime from,
    DateTime to,
  ) {
    final available = [
      for (final type in types)
        if (_health.isDataTypeAvailable(type)) type,
    ];
    if (available.isEmpty) return Future.value(const []);
    return _health.getHealthDataFromTypes(
      types: available,
      startTime: from,
      endTime: to,
    );
  }

  Future<List<SleepStageSample>> sleepStages(DateTime from, DateTime to) async {
    final points = await _read(_sleepStages.keys.toList(), from, to);
    return [
      for (final point in points)
        if (_sleepStages[point.type] case final stage?)
          SleepStageSample(
            start: point.dateFrom,
            end: point.dateTo,
            stage: stage,
            source: point.sourceId.isEmpty ? point.sourceName : point.sourceId,
          ),
    ];
  }

  Future<List<HrvSample>> heartRateVariability(
    DateTime from,
    DateTime to,
  ) async {
    final points = await _read(
      const [
        HealthDataType.HEART_RATE_VARIABILITY_SDNN,
        HealthDataType.HEART_RATE_VARIABILITY_RMSSD,
      ],
      from,
      to,
    );
    return [
      for (final point in points)
        if (point.value case NumericHealthValue(:final numericValue))
          HrvSample(
            point.dateFrom,
            numericValue.toDouble(),
            point.type == HealthDataType.HEART_RATE_VARIABILITY_RMSSD
                ? HrvKind.rmssd
                : HrvKind.sdnn,
          ),
    ];
  }

  /// Readings of the numeric [type], each turned by [convert].
  Future<List<HealthReading>> readings(
    HealthDataType type,
    DateTime from,
    DateTime to, {
    double Function(double)? convert,
  }) async => [
    for (final point in await _read([type], from, to))
      if (point.value case NumericHealthValue(:final numericValue))
        HealthReading(
          point.dateFrom,
          point.dateTo,
          (convert ?? (v) => v)(numericValue.toDouble()),
        ),
  ];

  Future<List<TemperatureSample>> sleepTemperatures(
    DateTime from,
    DateTime to,
  ) async {
    final type = await _temperatureType();
    if (type == null) return const [];
    return [
      for (final point in await _read([type], from, to))
        if (temperatureOf(point.value) case (final celsius, final kind))
          TemperatureSample(point.dateFrom, point.dateTo, celsius, kind),
    ];
  }

  Future<({double? total})> activityTotal(
    ActivityTotal kind,
    DateTime from,
    DateTime to,
  ) async {
    final type = switch (kind) {
      ActivityTotal.steps => HealthDataType.STEPS,
      ActivityTotal.activeEnergy => HealthDataType.ACTIVE_ENERGY_BURNED,
    };
    final seconds = to.difference(from).inSeconds;
    if (seconds <= 0 || !_health.isDataTypeAvailable(type)) {
      return (total: null);
    }
    // Health Connect refuses a total without the read permission with the
    // same error as a failure; a refused permission is no data, not one.
    // HealthKit hides a refusal and counts only this app's samples.
    if (Platform.isAndroid && await _health.hasPermissions([type]) != true) {
      return (total: null);
    }
    // One interval over the whole span: the store's own total, which
    // counts a phone and a watch that both counted steps once.
    final points = await _health.getHealthIntervalDataFromTypes(
      startDate: from,
      endDate: to,
      types: [type],
      interval: seconds,
    );
    double? total;
    for (final point in points) {
      if (point.value case NumericHealthValue(:final numericValue)) {
        total = (total ?? 0) + numericValue.toDouble();
      }
    }
    return (total: total);
  }
}

/// Blood oxygen in percent: HealthKit gives a fraction (0.97), Health
/// Connect a percentage (97).
double oxygenPercentOf(double raw) => raw <= 1 ? raw * 100 : raw;

/// The temperature of a sample: Apple's wrist temperature in degrees,
/// Health Connect's skin temperature as its deviation from the device's
/// baseline (`SkinTemperatureRecord` stores deltas; the baseline is
/// optional and often missing). `null` for anything else.
@visibleForTesting
(double, TemperatureKind)? temperatureOf(HealthValue value) => switch (value) {
  SkinTemperatureHealthValue(:final temperatureDelta) => (
    temperatureDelta,
    TemperatureKind.deviation,
  ),
  NumericHealthValue(:final numericValue) => (
    numericValue.toDouble(),
    TemperatureKind.celsius,
  ),
  _ => null,
};

/// The major version of iOS in [osVersion] (`Version 17.4 (Build 21E213)`);
/// 0 when it cannot be read.
@visibleForTesting
int iosMajorVersion(String osVersion) =>
    int.tryParse(RegExp(r'(\d+)\.').firstMatch(osVersion)?.group(1) ?? '') ?? 0;
