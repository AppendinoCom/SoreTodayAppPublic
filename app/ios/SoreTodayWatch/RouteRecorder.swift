import CoreLocation
import HealthKit

/// The GPS route of an outdoor part (outdoor run, ride, hike, open-water
/// swim), saved with its Health workout.
@MainActor
final class RouteRecorder: NSObject, CLLocationManagerDelegate {
  private let manager = CLLocationManager()
  private let builder: HKWorkoutRouteBuilder

  init(store: HKHealthStore) {
    builder = HKWorkoutRouteBuilder(healthStore: store, device: nil)
    super.init()
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyBest
    manager.activityType = .fitness
  }

  func start() {
    manager.requestWhenInUseAuthorization()
    manager.startUpdatingLocation()
  }

  /// Stops and attaches the route to [workout].
  func finish(with workout: HKWorkout) async {
    manager.stopUpdatingLocation()
    _ = try? await builder.finishRoute(with: workout, metadata: nil)
  }

  func stop() { manager.stopUpdatingLocation() }

  nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    let good = locations.filter { $0.horizontalAccuracy >= 0 && $0.horizontalAccuracy <= 50 }
    guard !good.isEmpty else { return }
    Task { @MainActor in try? await self.builder.insertRouteData(good) }
  }
}
