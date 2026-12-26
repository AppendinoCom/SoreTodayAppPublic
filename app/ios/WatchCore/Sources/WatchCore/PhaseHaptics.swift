import Foundation

/// One tap of a haptic pattern and how long after the one before it it
/// comes. The watch app plays each as the matching `WKHapticType`.
public struct HapticStep: Equatable {
  public enum Tap: Equatable { case notification, start, click }

  public let tap: Tap
  public let after: TimeInterval

  public init(_ tap: Tap, after: TimeInterval = 0) {
    self.tap = tap
    self.after = after
  }
}

/// How a cardio session's phases are felt on the wrist: the change of
/// phase as three strong taps, unlike any single cue the app plays, and
/// a light click for each second of the countdown before it.
public enum PhaseHaptics {
  /// How many seconds before a timed phase ends the countdown starts.
  public static let countdownSeconds = 3

  public static let change: [HapticStep] = [
    HapticStep(.notification),
    HapticStep(.notification, after: 0.55),
    HapticStep(.start, after: 0.55),
  ]

  public static let countdown: [HapticStep] = [HapticStep(.click)]
}

/// The heart rate the watch shows and counts, and where it comes from: a
/// strap the phone forwards while it is fresh, else the watch's own
/// sensor; with the watch preferred ([prefersWatch]) its own sensor
/// first and the strap standing in while the sensor gives nothing.
public enum WatchHeart {
  public static let fresh: TimeInterval = 10
  /// The source a reading of the watch's own sensor names.
  public static let watchName = "Apple Watch"

  public static func choose(
    own: Int?, strap: (bpm: Int, name: String, at: Date)?, now: Date, prefersWatch: Bool
  ) -> (bpm: Int?, source: String) {
    let watch = watchName
    let freshStrap = strap.flatMap { now.timeIntervalSince($0.at) < fresh ? $0 : nil }
    if prefersWatch, let own { return (own, watch) }
    if let freshStrap { return (freshStrap.bpm, freshStrap.name) }
    return (own, watch)
  }
}
