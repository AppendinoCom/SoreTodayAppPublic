import Foundation

/// The rest the phone runs, shown here as a rest after Done is
/// (docs/watch/protocol.md, "rest"): however it was started on the phone
/// (a set logged there, the Rest button), moved or skipped there.
extension WorkoutFlow {
  /// Two ends this close are the same rest: the phone's clock and the
  /// watch's round differently.
  static let sameRest: TimeInterval = 0.5

  /// Takes the phone's running rest from its view, called with every view.
  ///
  /// - A rest new to the watch shows at once over the set or the next
  ///   exercise, and goes back there when it ends.
  /// - The rest on screen (the phone's, or the one after Done here that
  ///   the phone started too) takes the phone's end when it moves.
  /// - The phone's rest gone (skipped, or the next set logged there) ends
  ///   the rest shown for it.
  /// - The rest last taken is not taken again: a Skip here holds while the
  ///   phone still has it, until it hears of the Skip.
  public mutating func followPhoneRest(now: Date) {
    guard let ends = view.restEndsAt, ends > now else {
      if restFollowsPhone, case .rest = phase { endRest() }
      phoneRest = nil
      return
    }
    if let taken = phoneRest, Self.isSame(ends, taken) { return }
    phoneRest = ends
    switch phase {
    case .rest(_, let next):
      phase = .rest(endsAt: ends, next: next)
      restFollowsPhone = true
    case .set, .nextExercise:
      guard let ref = cursor else { return }
      restReturn = phase
      restFollowsPhone = true
      phase = .rest(endsAt: ends, next: ref)
    case .timing, .finish, .summary:
      // A timed set runs, the lifter is saying what the set came to, or
      // nothing is left: nothing to rest before.
      break
    }
  }

  /// Skip on the rest: it ends here, and the phone's with it.
  public mutating func skipRest(now: Date) -> WatchEvent? {
    guard case .rest = phase else { return nil }
    endRest()
    return .restChanged(view.id, endsAt: nil, at: now)
  }

  /// The set the rest on screen leads to: the one a rest of the phone
  /// interrupted while it is open, else the first open one after it.
  public var setAfterRest: SetRef? {
    if restReturn != nil, let ref = cursor, isOpen(ref) { return ref }
    return openAfter(cursor)
  }

  /// Whether [ref] still waits to be done.
  func isOpen(_ ref: SetRef) -> Bool {
    set(ref) != nil && !isLogged(ref) && !skipped.contains(ref)
      && exercise(ref.exerciseKey)?.isClosed != true
  }

  static func isSame(_ a: Date, _ b: Date) -> Bool {
    abs(a.timeIntervalSince(b)) < sameRest
  }
}

/// What the wrist feels of a rest (W5).
public enum RestCue: Equatable {
  /// Ten seconds left.
  case soon
  /// The rest is over: strong, twice, so it is felt with the phone silent.
  case end

  /// How long before the end [soon] comes.
  public static let soonLead: TimeInterval = 10

  /// A rest that stops this close to its end (or after it) ran out: the
  /// phone's word that it is over may come a moment before the watch's own
  /// timer, and the end is felt all the same. Stopped earlier, it was
  /// skipped: no cue.
  public static let endSlack: TimeInterval = 3

  /// Whether a rest ending at [endsAt] that stopped at [now] ran out.
  public static func ranOut(endsAt: Date, now: Date) -> Bool {
    now.timeIntervalSince(endsAt) >= -endSlack
  }

  /// The cues still to come for a rest ending at [endsAt], seen at [now],
  /// with the seconds from now to each.
  public static func plan(endsAt: Date, now: Date) -> [(cue: RestCue, after: TimeInterval)] {
    let left = endsAt.timeIntervalSince(now)
    var cues: [(cue: RestCue, after: TimeInterval)] = []
    if left - soonLead > 0 { cues.append((.soon, left - soonLead)) }
    cues.append((.end, max(0, left)))
    return cues
  }
}

extension FlowPhase {
  /// W5: a rest is on screen.
  public var isRest: Bool {
    if case .rest = self { return true }
    return false
  }
}
