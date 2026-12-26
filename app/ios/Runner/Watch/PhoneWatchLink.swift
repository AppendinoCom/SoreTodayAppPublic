import Flutter
import HealthKit
import UserNotifications
import WatchConnectivity

/// The phone's native side of the Apple Watch link (docs/watch/protocol.md):
/// the mirrored workout session while a workout runs (iOS 17+), else
/// WatchConnectivity, to the watch; the `soretoday/watch` platform channel
/// to Dart. The watch's events always go through the queue file first, so
/// none is lost while the Flutter engine is not running.
final class PhoneWatchLink: NSObject, WCSessionDelegate {
  static let shared = PhoneWatchLink()

  private let queue = WatchEventQueue()
  private let healthStore = HKHealthStore()
  private var channel: FlutterMethodChannel?
  private var latestState: String?
  /// A `MirroredWorkout` on iOS 17+.
  private var mirror: AnyObject?
  /// A `LiveActivityController` on iOS 16.2+ (P2).
  private var liveActivity: AnyObject?
  private var terminating: NSObjectProtocol?
  /// Each live reading of the watch, for the lock screen (P2).
  var onLive: ((String) -> Void)?
  /// Each state sent to the watch, for the lock screen (P2).
  var onState: ((String) -> Void)?
  /// Each rest the phone's timer starts, changes or stops (`nil`), for
  /// the lock screen (lib/features/workout/rest/rest_lock_screen.dart).
  var onRest: ((String?) -> Void)?
  /// When anything last came from the watch (an event, a live reading, a
  /// hello), for the Devices sheet (`linkStatus`).
  private var heardAt: Date?
  /// The status Dart was told last; a change is pushed as `linkChanged`.
  private var toldStatus: String?

  /// At launch, before the engine: events delivered in the background
  /// need the session's delegate in place.
  func activate() {
    if #available(iOS 17.0, *) { listenForMirroredWorkouts() }
    if #available(iOS 16.2, *) {
      let lockScreen = LiveActivityController()
      onState = { lockScreen.update(state: $0) }
      onLive = { lockScreen.update(live: $0) }
      onRest = { lockScreen.update(rest: $0) }
      liveActivity = lockScreen
      endWithTheApp(lockScreen)
    }
    guard WCSession.isSupported() else { return }
    WCSession.default.delegate = self
    WCSession.default.activate()
  }

  /// iOS ends the app while it runs (a swipe in the app switcher, unless
  /// it was suspended already): the lock screen keeps no workout that
  /// nothing would update, and no rest alert rings for it.
  @available(iOS 16.2, *)
  private func endWithTheApp(_ lockScreen: LiveActivityController) {
    terminating = NotificationCenter.default.addObserver(
      forName: UIApplication.willTerminateNotification, object: nil, queue: .main
    ) { _ in
      lockScreen.endAllNow()
      // The rest timer's alert (lib/features/workout/rest/rest_signals.dart).
      UNUserNotificationCenter.current().removePendingNotificationRequests(
        withIdentifiers: ["4001"])
    }
  }

  func attach(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "soretoday/watch", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in self?.handle(call, result) }
    self.channel = channel
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    switch call.method {
    case "sendState":
      if let json = call.arguments as? String { send(state: json) }
      result(nil)
    case "takeEvents":
      result(queue.takeAll())
    case "startWatchApp":
      startWatchApp(result)
    case "sendControl":
      if let action = call.arguments as? String { sendLive(["control": action]) }
      result(nil)
    case "sendStrap":
      if let json = call.arguments as? String { sendLive(["strap": json]) }
      result(nil)
    case "linkStatus":
      result(linkStatus())
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: To the watch

  @available(iOS 17.0, *)
  private func listenForMirroredWorkouts() {
    let mirror = MirroredWorkout()
    mirror.onPayload = { [weak self] payload in self?.receive(payload) }
    mirror.onStart = { [weak self] in
      if let state = self?.latestState { self?.send(state: state) }
      self?.heard()
    }
    mirror.onEnd = { [weak self] in self?.tellLinkChanged() }
    mirror.listen(on: healthStore)
    self.mirror = mirror
  }

  private func send(state json: String) {
    latestState = json
    onState?(json)
    if #available(iOS 17.0, *), let mirror = mirror as? MirroredWorkout, mirror.isLive {
      Task { await mirror.send(["state": json]) }
    }
    let session = WCSession.default
    guard WCSession.isSupported(), session.activationState == .activated,
      session.isPaired, session.isWatchAppInstalled
    else { return }
    try? session.updateApplicationContext(["state": json])
    if session.isReachable {
      session.sendMessage(["state": json], replyHandler: nil, errorHandler: nil)
    }
  }

  /// A control for the watch's cardio session (P1): live only, so a tap
  /// that cannot reach the watch is dropped.
  /// A control or a strap reading: over the mirror, else a message while
  /// the watch is awake; never queued, a late one is of no use.
  private func sendLive(_ payload: [String: String]) {
    if #available(iOS 17.0, *), let mirror = mirror as? MirroredWorkout, mirror.isLive {
      Task { await mirror.send(payload) }
      return
    }
    let session = WCSession.default
    guard WCSession.isSupported(), session.activationState == .activated, session.isReachable
    else { return }
    session.sendMessage(payload, replyHandler: nil, errorHandler: nil)
  }

  /// Opens the watch app for a workout started on the phone (W16).
  private func startWatchApp(_ result: @escaping FlutterResult) {
    guard HKHealthStore.isHealthDataAvailable(), WCSession.isSupported(),
      WCSession.default.isPaired, WCSession.default.isWatchAppInstalled
    else { return result(false) }
    let configuration = HKWorkoutConfiguration()
    configuration.activityType = .traditionalStrengthTraining
    configuration.locationType = .indoor
    healthStore.startWatchApp(with: configuration) { success, _ in
      DispatchQueue.main.async { result(success) }
    }
  }

  // MARK: From the watch

  private func receive(_ payload: [String: Any]) {
    DispatchQueue.main.async { self.heard() }
    if let live = payload["live"] as? String {
      DispatchQueue.main.async {
        self.channel?.invokeMethod("live", arguments: live)
        self.onLive?(live)
      }
      return
    }
    if let heart = payload["heart"] as? String {
      DispatchQueue.main.async { self.channel?.invokeMethod("heart", arguments: heart) }
      return
    }
    guard let event = payload["event"] as? String, queue.append(event) else { return }
    DispatchQueue.main.async { self.channel?.invokeMethod("eventsAvailable", arguments: nil) }
  }

  func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
    receive(message)
  }

  func session(
    _ session: WCSession, didReceiveMessage message: [String: Any],
    replyHandler: @escaping ([String: Any]) -> Void
  ) {
    // The watch asks for the state (it may have woken this app).
    if message["hello"] != nil {
      DispatchQueue.main.async {
        self.heard()
        replyHandler(self.latestState.map { ["state": $0] } ?? [:])
      }
      return
    }
    receive(message)
    replyHandler([:])
  }

  func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
    receive(userInfo)
  }

  func session(
    _ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?
  ) {
    if let latestState { DispatchQueue.main.async { self.send(state: latestState) } }
    DispatchQueue.main.async { self.tellLinkChanged() }
  }

  func sessionReachabilityDidChange(_ session: WCSession) {
    if let latestState, session.isReachable {
      DispatchQueue.main.async { self.send(state: latestState) }
    }
    DispatchQueue.main.async { self.tellLinkChanged() }
  }

  /// Paired, unpaired, the watch app installed or removed.
  func sessionWatchStateDidChange(_ session: WCSession) {
    DispatchQueue.main.async { self.tellLinkChanged() }
  }

  // MARK: What is connected (the Devices sheet)

  /// What the phone knows of the watch now, as JSON: WatchConnectivity's
  /// own flags, whether the watch's workout session is mirrored here, and
  /// when anything last came from the watch. No link quality: there is no
  /// measurement of one.
  private func linkStatus() -> String {
    let supported = WCSession.isSupported()
    let session = WCSession.default
    let activated = supported && session.activationState == .activated
    var status: [String: Any] = [
      "supported": supported,
      "activated": activated,
      "paired": activated && session.isPaired,
      "installed": activated && session.isPaired && session.isWatchAppInstalled,
      "reachable": activated && session.isReachable,
      "mirrored": isMirrored,
    ]
    if let heardAt { status["heardAt"] = ISO8601DateFormatter().string(from: heardAt) }
    let data = (try? JSONSerialization.data(withJSONObject: status, options: .sortedKeys)) ?? Data()
    return String(data: data, encoding: .utf8) ?? "{}"
  }

  private var isMirrored: Bool {
    if #available(iOS 17.0, *), let mirror = mirror as? MirroredWorkout { return mirror.isLive }
    return false
  }

  /// Something came from the watch. Told to Dart when it had been quiet
  /// for a while, not on every live reading.
  private func heard() {
    let quiet = heardAt.map { Date().timeIntervalSince($0) > 20 } ?? true
    heardAt = Date()
    if quiet { tellLinkChanged(force: true) }
  }

  /// Pushes the status to Dart when it changed (on the main queue).
  private func tellLinkChanged(force: Bool = false) {
    let status = linkStatus()
    let flags = status.replacingOccurrences(
      of: #","heardAt":"[^"]*""#, with: "", options: .regularExpression)
    guard force || flags != toldStatus else { return }
    toldStatus = flags
    channel?.invokeMethod("linkChanged", arguments: status)
  }

  func sessionDidBecomeInactive(_ session: WCSession) {}

  func sessionDidDeactivate(_ session: WCSession) {
    session.activate()
  }
}
