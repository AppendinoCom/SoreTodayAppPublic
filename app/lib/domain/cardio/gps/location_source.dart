import 'gps_fix.dart';

/// What the app may do with the phone's location.
enum LocationAccess {
  /// Precise location while the app is in use.
  granted,

  /// Only an approximate location (iOS "Precise: Off", Android
  /// "Approximate"): kilometres off, no use for a route.
  reduced,

  /// Not asked yet, or refused once: the app may ask.
  notAsked,

  /// Refused for good: only the phone's settings can change it.
  denied,

  /// Location services are off for the whole phone.
  servicesOff,
}

/// Why a stream of fixes ended or cannot keep up in the background.
enum LocationProblem {
  /// The phone would not let the recording run with the screen locked
  /// (no background mode, the foreground service refused): fixes come
  /// only while the app is on screen.
  noBackground,

  /// Access was taken away or location turned off mid-session.
  lost,
}

/// An error a fix stream reports.
class LocationStreamError implements Exception {
  const LocationStreamError(this.problem);

  final LocationProblem problem;

  @override
  String toString() => 'LocationStreamError($problem)';
}

/// The phone's location, behind an interface: the platform plugin in the
/// app, a fake in tests. Nothing here is called unless the lifter chose
/// GPS for an outing.
abstract interface class LocationSource {
  /// The access the app has now, without asking.
  Future<LocationAccess> access();

  /// Asks for location while the app is in use (never "always") and gives
  /// what the lifter chose.
  Future<LocationAccess> requestAccess();

  /// Fixes until the subscription is cancelled. With [background], the
  /// recording goes on with the screen locked (iOS background location,
  /// Android foreground service with its notification); when the phone
  /// refuses that, the stream reports a [LocationStreamError] with
  /// [LocationProblem.noBackground] and goes on in the foreground.
  Stream<GpsFix> fixes({required bool background});

  /// Opens the app's page in the phone's settings.
  Future<void> openSettings();
}
