import ActivityKit
import Foundation

/// The running workout on the lock screen and in the Dynamic Island (P2).
/// Compiled into the phone app and its Live Activity extension.
@available(iOS 16.2, *)
struct WorkoutActivityAttributes: ActivityAttributes {
  struct ContentState: Codable, Hashable {
    /// Strength: the exercise; cardio: the segment (`Run`, `Warm-up`).
    var title: String
    /// Strength: `Set 2/4`; cardio: `4:12 left · 3 of 6`.
    var detail: String
    /// Cardio: the heart-rate zone 1–5 and the heart rate.
    var zone: Int?
    var heartRate: Int?
    /// Cardio: the segment's end, counted down by itself.
    var endsAt: Date?
    /// Strength: the end of the rest that runs, counted down by itself;
    /// `nil` while none does.
    var restEndsAt: Date?
    /// The language the app is shown in, for the words the activity adds
    /// itself; `nil` in one started by a build from before.
    var language: String?
  }

  /// The workout's name, fixed for the activity.
  var workoutName: String
  var startedAt: Date
  /// The workout on the phone the activity shows; `nil` in an activity
  /// started by a build from before it was kept.
  var workoutId: String?

  /// Where a tap on the activity leads: the workout's screen, or Today
  /// when it is gone (lib/features/workout/live_activity_link.dart).
  var link: URL? {
    guard let workoutId else { return nil }
    var parts = URLComponents()
    parts.scheme = "com.techcloud.soretoday"
    parts.host = "workout"
    parts.path = "/" + workoutId
    return parts.url
  }
}

/// The zone colours shared with the watch and the app (§4).
let workoutZoneColors: [UInt32] = [0x5B8DB8, 0x3CC57E, 0xE8B429, 0xF07C2E, 0xFF4F8B]

@available(iOS 16.2, *)
extension WorkoutActivityAttributes.ContentState {
  /// What the activity shows at [now], [isStale] once its stale date has
  /// passed (`LiveActivityRules.staleDate`: the rest's end during a rest).
  /// A rest still running counts down. A rest whose end has passed shows
  /// no timer, only the exercise and the set due next: the app may be
  /// suspended and unable to say so, but the rest is over either way.
  /// Stale otherwise, it shows no countdown or heart rate that would look
  /// live: the app is not updating it.
  func shown(isStale: Bool, now: Date) -> Self {
    if let rest = restEndsAt, rest <= now {
      return .init(
        title: title, detail: Words(language).restOver(detail: detail), language: language)
    }
    guard isStale else { return self }
    return .init(title: title, detail: Words(language).notUpdating, language: language)
  }
}
