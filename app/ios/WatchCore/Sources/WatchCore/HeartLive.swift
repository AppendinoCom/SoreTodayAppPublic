import Foundation

/// The watch's own heart rate for the phone during any part of a workout,
/// strength included (protocol `heart`): the phone's Devices sheet shows it
/// and uses it when the watch is the heart-rate source. Never a strap's
/// reading: the phone has that itself.
public struct HeartLive: Encodable, Equatable {
  public var workoutId: String
  public var at: String
  public var hr: Int

  public init(workoutId: String, hr: Int, now: Date) {
    self.workoutId = workoutId
    at = WireDates.format(now)
    self.hr = hr
  }

  public func json() -> String {
    let encoder = JSONEncoder()
    encoder.outputFormatting = .sortedKeys
    return (try? encoder.encode(self)).flatMap { String(data: $0, encoding: .utf8) } ?? "{}"
  }
}

/// How often the watch sends [HeartLive]: each new reading, at most one in
/// [every] seconds, so a burst of samples does not flood the link.
public struct HeartFeed: Equatable {
  public var every: TimeInterval
  private var sentAt: Date?

  public init(every: TimeInterval = 2) { self.every = every }

  /// Whether a reading at [now] goes out; if so, it counts as sent.
  public mutating func take(now: Date) -> Bool {
    if let sentAt, now.timeIntervalSince(sentAt) < every { return false }
    sentAt = now
    return true
  }
}
