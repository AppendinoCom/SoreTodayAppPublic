import Foundation

/// Whether the phone app answers, for the workout screen's hint
/// (docs/WATCH_APP.md, "iPhone not connected"). WatchConnectivity's
/// `isReachable` stays true while the iPhone is in range even when its
/// app was force-quit, so the watch also asks (`hello`) and counts an
/// unanswered question. Pure: every change is a call, time is passed in.
public struct PhoneContact: Equatable {
  /// How often the watch asks while a workout is open.
  public static let askEvery: TimeInterval = 30

  public private(set) var reachable = false
  public private(set) var lastHeard: Date?
  /// A question the phone did not answer, since it last said anything.
  public private(set) var unansweredSince: Date?

  public init() {}

  /// WatchConnectivity says the iPhone came into or went out of reach.
  public mutating func reach(_ isReachable: Bool) {
    reachable = isReachable
    if !isReachable { unansweredSince = nil }
  }

  /// Anything from the phone app: a state, a reply, a mirrored message.
  public mutating func heard(at now: Date) {
    lastHeard = now
    unansweredSince = nil
  }

  /// A `hello` came back with an error: the phone app did not answer.
  public mutating func unanswered(at now: Date) {
    if unansweredSince == nil { unansweredSince = now }
  }

  /// Whether sets go straight to the phone now; when not, they wait in
  /// the queue and the hint shows. Nothing on the watch is blocked.
  public var isConnected: Bool { reachable && unansweredSince == nil }

  /// Whether to ask the phone now, with a workout open.
  public func shouldAsk(now: Date, lastAsked: Date?) -> Bool {
    guard reachable else { return false }
    guard let lastAsked else { return true }
    return now.timeIntervalSince(lastAsked) >= Self.askEvery
  }
}
