import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import '../../domain/cardio/gps/gps_fix.dart';
import '../../domain/cardio/gps/location_source.dart';

/// The phone's location through the geolocator plugin (Core Location on
/// iOS, the fused provider on Android). No map service, no key.
///
/// Settings, chosen for a route good enough for pace at a fair battery
/// cost:
///
/// * accuracy "best" (satellites), not "best for navigation" (adds the
///   car-navigation sensor fusion and costs more). Anything coarser uses
///   Wi-Fi and cell towers, tens of metres off: useless for a pace.
/// * no distance filter: fixes come even standing still, which is how
///   auto-pause sees a stop; the app's own filter drops the jitter.
/// * Android: a fix every 2 s. The satellite receiver stays on at any
///   interval under about 5 s, so a shorter one costs little more and a
///   longer one would round the corners of a route.
/// * iOS: activity type "fitness", and no automatic pausing by the
///   system (it would stop the updates at a red light and resume late);
///   the blue bar shows while the app records in the background.
class GeolocatorSource implements LocationSource {
  GeolocatorSource({
    required this.notificationTitle,
    required this.notificationText,
  });

  /// The Android foreground-service notification's text.
  final String notificationTitle;
  final String notificationText;

  @override
  Future<LocationAccess> access() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.servicesOff;
    }
    return _accessOf(await Geolocator.checkPermission());
  }

  @override
  Future<LocationAccess> requestAccess() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.servicesOff;
    }
    return _accessOf(await Geolocator.requestPermission());
  }

  Future<LocationAccess> _accessOf(LocationPermission permission) async {
    switch (permission) {
      case LocationPermission.denied:
        return LocationAccess.notAsked;
      case LocationPermission.deniedForever:
        return LocationAccess.denied;
      case LocationPermission.unableToDetermine:
        return LocationAccess.notAsked;
      case LocationPermission.whileInUse:
      case LocationPermission.always:
        final accuracy = await Geolocator.getLocationAccuracy();
        return accuracy == LocationAccuracyStatus.reduced
            ? LocationAccess.reduced
            : LocationAccess.granted;
    }
  }

  @override
  Stream<GpsFix> fixes({required bool background}) {
    late final StreamController<GpsFix> controller;
    StreamSubscription<Position>? subscription;

    void listen(bool inBackground) {
      subscription =
          Geolocator.getPositionStream(
            locationSettings: _settings(inBackground),
          ).listen(
            (position) => controller.add(_fixOf(position)),
            onError: (Object error) {
              if (inBackground && error is PlatformException) {
                // The foreground service or background mode was refused:
                // carry on while the app is on screen.
                controller.addError(
                  const LocationStreamError(LocationProblem.noBackground),
                );
                subscription?.cancel();
                listen(false);
                return;
              }
              controller.addError(
                const LocationStreamError(LocationProblem.lost),
              );
            },
          );
    }

    controller = StreamController<GpsFix>(
      onListen: () => listen(background),
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  LocationSettings _settings(bool background) {
    if (Platform.isAndroid) {
      return AndroidSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 0,
        intervalDuration: const Duration(seconds: 2),
        foregroundNotificationConfig: background
            ? ForegroundNotificationConfig(
                notificationTitle: notificationTitle,
                notificationText: notificationText,
                notificationIcon: const AndroidResource(
                  name: 'ic_notification',
                ),
                setOngoing: true,
              )
            : null,
      );
    }
    if (Platform.isIOS) {
      return AppleSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 0,
        activityType: ActivityType.fitness,
        pauseLocationUpdatesAutomatically: false,
        allowBackgroundLocationUpdates: background,
        showBackgroundLocationIndicator: background,
      );
    }
    return const LocationSettings(accuracy: LocationAccuracy.best);
  }

  @override
  Future<void> openSettings() => Geolocator.openAppSettings();
}

GpsFix _fixOf(Position p) => GpsFix(
  latitude: p.latitude,
  longitude: p.longitude,
  time: p.timestamp,
  accuracy: p.accuracy,
  altitude: p.altitude == 0 && p.altitudeAccuracy == 0 ? null : p.altitude,
  altitudeAccuracy: p.altitudeAccuracy > 0 ? p.altitudeAccuracy : null,
  speed: p.speed >= 0 ? p.speed : null,
);
