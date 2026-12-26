import Foundation

/// The live reading the watch sends the phone during a cardio session
/// (protocol `live`; P1 and the lock screen P2).
public struct CardioLive: Encodable, Equatable {
  public var workoutId: String
  public var at: String
  public var exerciseKey: String?
  public var hr: Int?
  public var zone: Int?
  public var targetZone: Int?
  public var source: String?
  public var segment: Int?
  public var segments: Int?
  public var title: String?
  public var left: Int?
  public var metersLeft: Double?
  public var meters: Double?
  public var pace: Double?
  public var elapsed: Int
  public var paused: Bool
  public var estimate: Bool
  /// Average heart rate of the session and seconds in zones 1–5 so far.
  public var avg: Int?
  public var zoneSeconds: [Int]?

  public init(
    flow: CardioFlow, workoutId: String, exerciseKey: String?, source: String?,
    estimate: Bool, now: Date
  ) {
    self.workoutId = workoutId
    at = WireDates.format(now)
    self.exerciseKey = exerciseKey
    hr = flow.heartRate
    zone = flow.currentZone
    targetZone = flow.current?.zone
    self.source = source
    segment = flow.isFinished ? nil : flow.index + 1
    segments = flow.segments.count
    title = flow.current?.title
    left = flow.timeLeft(at: now)
    metersLeft = flow.metersLeft
    meters = flow.meters > 0 ? flow.meters : nil
    pace = Self.pace(seconds: flow.elapsed(at: now), meters: flow.meters)
    elapsed = Int(flow.elapsed(at: now))
    paused = flow.isPaused
    self.estimate = estimate
    avg = flow.averageHeartRate
    zoneSeconds = flow.zones == nil ? nil : flow.zoneSeconds
  }

  /// Seconds per km; `nil` before 50 m.
  public static func pace(seconds: TimeInterval, meters: Double) -> Double? {
    meters >= 50 ? (seconds / (meters / 1000)).rounded() : nil
  }

  public func json() -> String {
    let encoder = JSONEncoder()
    encoder.outputFormatting = .sortedKeys
    return (try? encoder.encode(self)).flatMap { String(data: $0, encoding: .utf8) } ?? "{}"
  }
}
