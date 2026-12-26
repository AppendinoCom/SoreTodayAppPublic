import HealthKit

/// The phone's copy of the watch's running workout session (session
/// mirroring, iOS 17+): the live channel while a workout runs. The watch
/// starts it; iOS hands it over through the health store's mirroring
/// handler, which must be set at launch so it also wakes the app in the
/// background. Each message is one JSON object, `{"state": …}` or
/// `{"event": …}`, as on WatchConnectivity (docs/watch/protocol.md).
@available(iOS 17.0, *)
final class MirroredWorkout: NSObject, HKWorkoutSessionDelegate {
  /// Called on the main queue with each message from the watch.
  var onPayload: (([String: Any]) -> Void)?
  /// Called on the main queue when a mirrored session starts.
  var onStart: (() -> Void)?
  /// Called on the main queue when it ends, fails or loses the watch.
  var onEnd: (() -> Void)?

  private var session: HKWorkoutSession?

  func listen(on store: HKHealthStore) {
    store.workoutSessionMirroringStartHandler = { [weak self] session in
      DispatchQueue.main.async {
        guard let self else { return }
        session.delegate = self
        self.session = session
        self.onStart?()
      }
    }
  }

  var isLive: Bool { session != nil }

  /// Sends [payload] over the mirrored session; whether it went.
  @discardableResult
  func send(_ payload: [String: String]) async -> Bool {
    guard let session, let data = try? JSONSerialization.data(withJSONObject: payload) else {
      return false
    }
    do {
      try await session.sendToRemoteWorkoutSession(data: data)
      return true
    } catch {
      return false
    }
  }

  private func drop() {
    DispatchQueue.main.async {
      self.session = nil
      self.onEnd?()
    }
  }

  func workoutSession(
    _ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState,
    from fromState: HKWorkoutSessionState, date: Date
  ) {
    if toState == .ended || toState == .stopped { drop() }
  }

  func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
    drop()
  }

  func workoutSession(
    _ workoutSession: HKWorkoutSession, didDisconnectFromRemoteDeviceWithError error: Error?
  ) {
    drop()
  }

  func workoutSession(
    _ workoutSession: HKWorkoutSession, didReceiveDataFromRemoteWorkoutSession data: [Data]
  ) {
    for item in data {
      guard let payload = try? JSONSerialization.jsonObject(with: item) as? [String: Any] else {
        continue
      }
      DispatchQueue.main.async { self.onPayload?(payload) }
    }
  }
}
