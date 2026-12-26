import Foundation

/// A cardio session's clock as the phone keeps it (protocol `clock`): one
/// time for the phone and the watch. The session started at `startedAt`;
/// `paused` seconds were spent paused before `pausedAt` (set while
/// paused); segment `index` of `segments` is on, begun `segmentStart`
/// running seconds in. `changedAt` is the last start, pause, resume, next
/// or end on either device.
public struct CardioClock: Decodable, Equatable {
  public var startedAt: Date
  public var pausedAt: Date?
  public var paused: Int
  public var index: Int
  public var segments: Int
  public var segmentStart: Int
  public var changedAt: Date?

  public init(
    startedAt: Date, pausedAt: Date? = nil, paused: Int = 0, index: Int = 0, segments: Int,
    segmentStart: Int = 0, changedAt: Date? = nil
  ) {
    self.startedAt = startedAt
    self.pausedAt = pausedAt
    self.paused = paused
    self.index = index
    self.segments = segments
    self.segmentStart = segmentStart
    self.changedAt = changedAt
  }

  /// Every segment is done: the session ended.
  public var isEnded: Bool { index >= segments }

  /// Running seconds of the session at [now].
  public func elapsed(at now: Date) -> TimeInterval {
    (pausedAt ?? now).timeIntervalSince(startedAt) - TimeInterval(paused)
  }
}

/// What the watch's cardio session should do with the phone's clock.
public enum CardioSync: Equatable {
  case none
  /// The phone started the session: the watch starts it too, on the same
  /// clock, with no tap.
  case start(CardioClock)
  /// Both run it: the watch follows the phone's pauses, segments and end.
  case adopt(CardioClock)
}

extension WorkoutFlow {
  /// The phone's clock of the cardio exercise on screen; `nil` before it
  /// was started on either device.
  public var cardioClock: CardioClock? { currentExercise?.cardio?.clock }

  /// What to do with the phone's clock, given the exercise whose session
  /// runs on the watch ([running], `nil` for none) and whether one just
  /// ended here and waits for its effort or summary ([settling]).
  public func cardioSync(running: String?, settling: Bool) -> CardioSync {
    if let running {
      return exercise(running)?.cardio?.clock.map(CardioSync.adopt) ?? .none
    }
    guard let clock = cardioClock else { return .none }
    let waits: Bool
    switch phase {
    case .set, .nextExercise: waits = true
    default: waits = false
    }
    guard !settling, waits, !clock.isEnded, let key = cursor?.exerciseKey,
      !cardioSegments(of: key).isEmpty
    else { return .none }
    return .start(clock)
  }
}
