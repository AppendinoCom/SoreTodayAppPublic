import Foundation

/// When the watch asks whether a workout it holds is still going
/// (docs/watch/protocol.md, "A workout gone quiet"): the phone app may be
/// dead (swiped away) or the lifter may have walked off, and a running
/// Health session keeps the watch app in front on every wrist raise. The
/// watch never ends a workout by itself; it asks.
public struct QuietWorkout: Equatable {
  /// No word from the phone and nothing done on the watch for this long.
  public static let quiet: TimeInterval = 15 * 60
  /// "Keep going" puts the question off for this long.
  public static let snooze: TimeInterval = 15 * 60
  /// A Health session with no workout on screen (recovered after a crash)
  /// waits this long for the phone's state before asking.
  public static let orphanGrace: TimeInterval = 20

  /// The last state from the phone, or the last thing done on the watch:
  /// a set, a Crown turn, a tap.
  public var lastSign: Date
  /// "Keep going" was chosen; no question before then.
  public var snoozedUntil: Date?

  public init(lastSign: Date, snoozedUntil: Date? = nil) {
    self.lastSign = lastSign
    self.snoozedUntil = snoozedUntil
  }

  /// A state from the phone or something done on the watch.
  public mutating func sign(at now: Date) { lastSign = max(lastSign, now) }

  public mutating func keepGoing(now: Date) {
    snoozedUntil = now.addingTimeInterval(Self.snooze)
    sign(at: now)
  }

  /// What the watch holds, for [shouldAsk].
  public enum Holding: Equatable {
    /// Nothing: no question.
    case nothing
    /// A workout the phone started (or knows).
    case phoneWorkout(busy: Bool)
    /// A workout started on the watch with no phone in reach (W15): the
    /// lifter means it; no question.
    case aloneWorkout
    /// A Health session with no workout behind it (recovered).
    case orphanSession
  }

  /// Whether to ask "Keep going / End / Stop on watch" now. [busy]: a rest,
  /// a timed set or a cardio session runs; they end by themselves.
  public func shouldAsk(_ holding: Holding, now: Date) -> Bool {
    if let snoozedUntil, now < snoozedUntil { return false }
    let silent = now.timeIntervalSince(lastSign)
    switch holding {
    case .nothing, .aloneWorkout, .phoneWorkout(busy: true): return false
    case .phoneWorkout(busy: false): return silent >= Self.quiet
    case .orphanSession: return silent >= Self.orphanGrace
    }
  }
}

extension WorkoutFlow {
  /// A rest or a timed set is running: it ends by itself.
  public var isBusy: Bool {
    switch phase {
    case .rest, .timing: return true
    default: return false
    }
  }
}
