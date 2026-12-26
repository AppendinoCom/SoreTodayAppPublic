import Foundation

/// When the workout's Live Activity starts, goes stale and ends (see
/// docs/WATCH_APP.md, "Live Activity lifetime"). Plain values only, so
/// RunnerTests checks them without ActivityKit.
///
/// A killed app runs no code, so nothing can end its activity at once:
/// every update carries a stale date, the lock screen then says the
/// workout is not updating and shows no countdown or heart rate, and iOS
/// itself ends any activity after 8 hours. The next launch, a return to
/// the foreground and `applicationWillTerminate` (where iOS calls it)
/// end or refresh what is left.
enum LiveActivityRules {
  /// A strength workout's state changes with each set; a quarter of an
  /// hour without one (a long rest at most) means no one is updating it.
  static let strengthStaleAfter: TimeInterval = 15 * 60
  /// The watch sends cardio readings every few seconds; two minutes of
  /// silence means the link or the app is gone.
  static let cardioStaleAfter: TimeInterval = 2 * 60

  /// The stale date of an update made at [now]: a cardio reading
  /// ([isCardio]) or a strength state. During a rest ([restEndsAt]) it is
  /// the rest's end, if that comes first: iOS then draws the activity
  /// again, so its countdown gives way to the set due next even while
  /// the app is suspended (`ContentState.shown`).
  static func staleDate(now: Date, isCardio: Bool, restEndsAt: Date? = nil) -> Date {
    let usual = now.addingTimeInterval(isCardio ? cardioStaleAfter : strengthStaleAfter)
    guard let restEndsAt, restEndsAt > now else { return usual }
    return min(usual, restEndsAt)
  }

  /// A rest the phone's rest timer runs (lib/domain/live_activity/
  /// lock_screen_rest.dart).
  struct Rest: Equatable {
    let workoutId: String
    let endsAt: Date
  }

  /// The rest in [json] (`{"workoutId", "endsAt": ms since 1970}`);
  /// `nil` for none or anything else.
  static func rest(json: String?) -> Rest? {
    guard let data = json?.data(using: .utf8),
      let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
      let id = object["workoutId"] as? String,
      let millis = object["endsAt"] as? NSNumber
    else { return nil }
    return Rest(workoutId: id, endsAt: Date(timeIntervalSince1970: millis.doubleValue / 1000))
  }

  /// When the rest of [workoutId] ends, while it still runs at [now]: a
  /// rest of another workout, or one over, counts no more.
  static func restEnd(_ rest: Rest?, workoutId: String, now: Date) -> Date? {
    guard let rest, rest.workoutId == workoutId, rest.endsAt > now else { return nil }
    return rest.endsAt
  }

  /// What to do with the activities there are (the workout id each was
  /// started for; `nil` for one from an older build) when the phone's
  /// state names [openWorkoutId] as the workout in progress (`nil`: none,
  /// or it is finished). At most one is kept, the first of that workout;
  /// every other ends.
  static func reconcile(existing: [String?], openWorkoutId: String?) -> (keep: Int?, end: [Int]) {
    let keep = openWorkoutId.flatMap { id in existing.firstIndex { $0 == id } }
    return (keep, existing.indices.filter { $0 != keep })
  }

  /// Whether the lifter has done anything in [workout] (the `workout` of
  /// a state for the watch): a set logged, an exercise skipped or
  /// completed. Opening a workout alone starts no activity.
  static func hasWork(_ workout: [String: Any]) -> Bool {
    let exercises = workout["exercises"] as? [[String: Any]] ?? []
    return exercises.contains { exercise in
      if exercise["skipped"] as? Bool == true || exercise["completed"] as? Bool == true {
        return true
      }
      let sets = exercise["sets"] as? [[String: Any]] ?? []
      return sets.contains { $0["logged"] is [String: Any] }
    }
  }
}
