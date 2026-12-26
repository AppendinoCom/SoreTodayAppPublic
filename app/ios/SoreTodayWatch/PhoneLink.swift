import Foundation
import WatchConnectivity

/// The watch's link to the phone. Events always go over WatchConnectivity,
/// and while a workout runs first over the mirrored workout session
/// ([mirror]) too, which is faster but may lose them (`EventDelivery`).
/// The phone's state comes in as
/// the application context (latest wins) and as messages while both are
/// awake; events go out as messages when the phone is reachable, else
/// queued with `transferUserInfo`, which delivers them in order later.
final class PhoneLink: NSObject, WCSessionDelegate {
  /// Called on the main queue with each state JSON from the phone.
  var onState: ((String) -> Void)?
  /// Called on the main queue with a control from the phone (P1):
  /// `nextSegment`, `pause`, `resume` or `end`.
  var onControl: ((String) -> Void)?
  /// Called on the main queue with a strap reading the phone forwards:
  /// beats per minute and the strap's name (§4, heart-rate source).
  var onStrap: ((Int, String) -> Void)?
  /// Called on the main queue when the phone comes into or goes out of
  /// reach (W15).
  var onReachability: ((Bool) -> Void)?
  /// Sends over the mirrored workout session; whether it went.
  var mirror: (([String: String]) async -> Bool)?
  /// Keeps the events in order: each send waits for the one before.
  private var tail: Task<Void, Never>?

  func activate() {
    guard WCSession.isSupported() else { return }
    WCSession.default.delegate = self
    WCSession.default.activate()
  }

  var isReachable: Bool { WCSession.isSupported() && WCSession.default.isReachable }

  /// The phone's latest state as the application context holds it.
  var latestState: String? {
    guard WCSession.isSupported(), WCSession.default.activationState == .activated else {
      return nil
    }
    return WCSession.default.receivedApplicationContext["state"] as? String
  }

  func send(_ eventJSON: String) {
    let before = tail
    let mirror = self.mirror
    tail = Task { @MainActor in
      await before?.value
      for channel in EventDelivery.channels(mirrorUp: mirror != nil) {
        switch channel {
        case .mirror: _ = await mirror?(["event": eventJSON])
        case .connectivity: self.sendOverConnectivity(eventJSON)
        }
      }
    }
  }

  /// Asks the phone for its state. A message wakes the phone app in the
  /// background even after it was swiped away; it answers with the state
  /// it has, and its next one comes as usual.
  /// [answered] is told on the main queue whether the phone app replied.
  func ping(answered: ((Bool) -> Void)? = nil) {
    let session = WCSession.default
    guard WCSession.isSupported(), session.activationState == .activated, session.isReachable
    else { return }
    session.sendMessage(
      ["hello": "1"],
      replyHandler: { [weak self] reply in
        self?.receive(reply)
        DispatchQueue.main.async { answered?(true) }
      },
      errorHandler: { _ in DispatchQueue.main.async { answered?(false) } })
  }

  /// A live reading for the phone (P1), or with [key] `heart` the watch's
  /// own heart rate: over the mirror, else a message when the phone is
  /// awake; never queued, the next one replaces it.
  func sendLive(_ json: String, key: String = "live") {
    let mirror = self.mirror
    Task { @MainActor in
      if let mirror, await mirror([key: json]) { return }
      let session = WCSession.default
      guard session.activationState == .activated, session.isReachable else { return }
      session.sendMessage([key: json], replyHandler: nil, errorHandler: nil)
    }
  }

  /// Messages from the phone over the mirrored session.
  func receiveMirrored(_ payload: [String: Any]) { receive(payload) }

  private func sendOverConnectivity(_ eventJSON: String) {
    let session = WCSession.default
    let payload: [String: Any] = ["event": eventJSON]
    guard session.activationState == .activated else {
      session.transferUserInfo(payload)
      return
    }
    if session.isReachable {
      session.sendMessage(payload, replyHandler: nil) { _ in
        // Not delivered: queue it. The phone drops a repeat by its id.
        session.transferUserInfo(payload)
      }
    } else {
      session.transferUserInfo(payload)
    }
  }

  private func receive(_ payload: [String: Any]) {
    if let control = payload["control"] as? String {
      DispatchQueue.main.async { self.onControl?(control) }
    }
    if let strap = payload["strap"] as? String, let reading = Self.strap(strap) {
      DispatchQueue.main.async { self.onStrap?(reading.bpm, reading.name) }
    }
    guard let state = payload["state"] as? String else { return }
    DispatchQueue.main.async { self.onState?(state) }
  }

  /// `{"bpm": 142, "name": "Polar H10"}`.
  static func strap(_ json: String) -> (bpm: Int, name: String)? {
    guard let data = json.data(using: .utf8),
      let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
      let bpm = object["bpm"] as? Int
    else { return nil }
    return (bpm, object["name"] as? String ?? Words.now.strap)
  }

  func session(
    _ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?
  ) {
    receive(session.receivedApplicationContext)
    sessionReachabilityDidChange(session)
  }

  func sessionReachabilityDidChange(_ session: WCSession) {
    let reachable = session.isReachable
    DispatchQueue.main.async { self.onReachability?(reachable) }
  }

  func session(_ session: WCSession, didReceiveApplicationContext context: [String: Any]) {
    receive(context)
  }

  func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
    receive(message)
  }
}
