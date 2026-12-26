import 'dart:async';

import 'package:soretoday/domain/cardio/gps/gps_fix.dart';
import 'package:soretoday/domain/cardio/gps/location_source.dart';

/// A phone's location for widget tests: access as set, fixes pushed by
/// the test.
class FakeLocationSource implements LocationSource {
  FakeLocationSource({
    this.current = LocationAccess.notAsked,
    this.onRequest = LocationAccess.granted,
    this.backgroundRefused = false,
  });

  LocationAccess current;

  /// What asking gives.
  LocationAccess onRequest;
  bool backgroundRefused;

  int requests = 0;
  int settingsOpened = 0;

  /// Whether a stream is being listened to: the location is being read.
  bool get isReading => _controller?.hasListener ?? false;
  bool? askedBackground;

  StreamController<GpsFix>? _controller;

  void push(GpsFix fix) => _controller?.add(fix);

  @override
  Future<LocationAccess> access() async => current;

  @override
  Future<LocationAccess> requestAccess() async {
    requests++;
    return current = onRequest;
  }

  @override
  Stream<GpsFix> fixes({required bool background}) {
    askedBackground = background;
    final controller = StreamController<GpsFix>();
    _controller = controller;
    if (background && backgroundRefused) {
      scheduleMicrotask(
        () => controller.addError(
          const LocationStreamError(LocationProblem.noBackground),
        ),
      );
    }
    return controller.stream;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}
