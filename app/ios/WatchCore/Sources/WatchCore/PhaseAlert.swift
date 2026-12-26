import Foundation

/// The end of a work phase felt on the wrist until the lifter notices it
/// (`CardioFlow.endsWork`): the strong pattern at once and again every
/// [repeatEvery] seconds, until a turn of the Digital Crown, a tap, a
/// double tap or leaving the app acknowledges it, or [givesUpAfter]
/// seconds have gone by. The session's clock never waits
/// for it. Pure: time is passed in.
public struct PhaseAlert: Equatable {
  public static let repeatEvery: TimeInterval = 1.5
  public static let givesUpAfter: TimeInterval = 20

  /// The segment the session moved on to.
  public let index: Int
  public let startedAt: Date
  /// How many times the pattern has played, the first at [startedAt].
  public private(set) var played = 1
  public private(set) var isAcknowledged = false

  public init(index: Int, at now: Date) {
    self.index = index
    startedAt = now
  }

  /// Whether it still asks to be noticed at [now].
  public func isActive(at now: Date) -> Bool {
    !isAcknowledged && now.timeIntervalSince(startedAt) < Self.givesUpAfter
  }

  /// Whether the pattern is due again at [now]; counts it as played. A
  /// late look plays once, never a burst for the repeats it missed.
  public mutating func isDue(at now: Date) -> Bool {
    guard isActive(at: now) else { return false }
    let due = Int(now.timeIntervalSince(startedAt) / Self.repeatEvery) + 1
    guard due > played else { return false }
    played = due
    return true
  }

  public mutating func acknowledge() { isAcknowledged = true }
}

/// Where a segment stands in its interval set: `round` of `rounds`.
public struct SegmentRound: Equatable {
  public let round: Int
  public let rounds: Int
}

extension CardioFlow {
  /// Whether the change to the segment at [index] ends a work phase: the
  /// only change felt until it is noticed. The lifter waits for a rest to
  /// end, so every other change is felt once.
  public func endsWork(at index: Int) -> Bool {
    segments.indices.contains(index - 1) && segments[index - 1].kind == "work"
  }

  /// The round the segment at [index] is in, when it is part of an
  /// interval set (the phone says which); `nil` outside one.
  public func round(at index: Int) -> SegmentRound? {
    guard segments.indices.contains(index), let round = segments[index].round,
      let rounds = segments[index].rounds, rounds > 1
    else { return nil }
    return SegmentRound(round: round, rounds: rounds)
  }

  /// The full-screen card of the segment at [index]: its name and length
  /// (`REST 0:30`), and the round under it (`Round 4 of 7`).
  public func phaseCard(at index: Int) -> (title: String, detail: String?) {
    guard segments.indices.contains(index) else { return ("", nil) }
    let segment = segments[index]
    let length = segment.seconds.map { " " + Display.clock($0) } ?? ""
    let title = Words.now.upper(segment.title) + length
    guard let round = round(at: index) else { return (title, nil) }
    return (title, Words.now.round(round: "\(round.round)", rounds: "\(round.rounds)"))
  }
}
