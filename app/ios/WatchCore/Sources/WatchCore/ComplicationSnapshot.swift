import Foundation

/// What the complications and the Smart Stack widget show (W14), written
/// by the watch app into the shared App Group and read by the widget
/// extension. Standalone: the extension compiles only this file.
public struct ComplicationSnapshot: Codable, Equatable {
  /// The App Group both the app and its widgets can read.
  public static let appGroup = "group.com.techcloud.soretoday"
  static let key = "complication"

  /// Today's program day without a workout, e.g. `Day 3: Lower · Week 1`.
  public var today: String?
  /// During a workout: the exercise, the set (`Set 2/4`) and the end of
  /// the rest, if resting.
  public var exercise: String?
  public var set: String?
  public var restEndsAt: Date?

  public init(today: String? = nil, exercise: String? = nil, set: String? = nil, restEndsAt: Date? = nil) {
    self.today = today
    self.exercise = exercise
    self.set = set
    self.restEndsAt = restEndsAt
  }

  public var isInWorkout: Bool { exercise != nil }

  public static func load(from defaults: UserDefaults?) -> ComplicationSnapshot {
    guard let data = defaults?.data(forKey: key),
      let snapshot = try? JSONDecoder().decode(ComplicationSnapshot.self, from: data)
    else { return ComplicationSnapshot() }
    return snapshot
  }

  /// Saves; whether anything changed.
  @discardableResult
  public func save(to defaults: UserDefaults?) -> Bool {
    guard let defaults, self != Self.load(from: defaults),
      let data = try? JSONEncoder().encode(self)
    else { return false }
    defaults.set(data, forKey: Self.key)
    return true
  }
}
