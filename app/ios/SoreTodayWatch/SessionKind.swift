import HealthKit

/// What a part of the workout is saved to Health as (docs/WATCH_APP.md §4):
/// strength, or a cardio activity with its place.
enum SessionKind: Equatable {
  case strength
  /// [activity] and [location] as the phone sends them (`CardioView`);
  /// [location] is `indoor`, `outdoor`, `pool` or `openWater` by now.
  case cardio(activity: String, location: String, poolLength: Int?)

  var label: String {
    switch self {
    case .strength: return "strength"
    case .cardio(let activity, _, _): return activity
    }
  }

  var isOutdoors: Bool {
    if case .cardio(_, let location, _) = self { return location == "outdoor" || location == "openWater" }
    return false
  }

  var isSwim: Bool {
    if case .cardio("swimming", _, _) = self { return true }
    return false
  }

  var configuration: HKWorkoutConfiguration {
    let configuration = HKWorkoutConfiguration()
    switch self {
    case .strength:
      configuration.activityType = .traditionalStrengthTraining
      configuration.locationType = .indoor
    case .cardio(let activity, let location, let poolLength):
      configuration.activityType = Self.activityType(activity)
      configuration.locationType = location == "outdoor" || location == "openWater" ? .outdoor : .indoor
      if activity == "swimming" {
        configuration.swimmingLocationType = location == "openWater" ? .openWater : .pool
        if location != "openWater" {
          configuration.lapLength = HKQuantity(unit: .meter(), doubleValue: Double(poolLength ?? 25))
        }
      }
    }
    return configuration
  }

  /// The distance Health measures for it, if any.
  var distanceType: HKQuantityType? {
    guard case .cardio(let activity, _, _) = self else { return nil }
    switch activity {
    case "running", "walking", "hiking": return HKQuantityType(.distanceWalkingRunning)
    case "cycling": return HKQuantityType(.distanceCycling)
    case "swimming": return HKQuantityType(.distanceSwimming)
    default: return nil
    }
  }

  static func activityType(_ name: String) -> HKWorkoutActivityType {
    switch name {
    case "running": return .running
    case "walking": return .walking
    case "cycling": return .cycling
    case "hiit": return .highIntensityIntervalTraining
    case "rowing": return .rowing
    case "elliptical": return .elliptical
    case "stairs": return .stairClimbing
    case "mixedCardio": return .mixedCardio
    case "swimming": return .swimming
    case "hiking": return .hiking
    default: return .other
    }
  }
}
