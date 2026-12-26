import Foundation
import HealthKit

/// The watch's Health workout, with live heart rate. Each stretch of one
/// kind is its own Health workout (docs/WATCH_APP.md §4): strength, then a
/// run, then strength again are three parts, saved back to back. Part 1
/// is tagged with the app's workout id (`HKMetadataKeyExternalUUID`), a
/// later part with `id:n`; the phone leaves them out of its own write.
///
/// The session is mirrored to the phone (watchOS 10): while it runs, the
/// phone's copy is the live channel both ways ([sendToPhone], [onPhone]).
@MainActor
final class HealthSession: NSObject, ObservableObject {
  @Published private(set) var heartRate: Int?
  @Published private(set) var isRunning = false
  /// Distance of the current part, metres, where Health measures one.
  @Published private(set) var meters: Double = 0
  @Published private(set) var kind: SessionKind = .strength
  /// The part being recorded, from 1.
  private(set) var part = 1
  private var route: RouteRecorder?
  /// Called with each heart rate the watch's own sensor measures.
  var onHeartRate: ((Int) -> Void)?
  /// Called with each message the phone sends over the mirrored session.
  var onPhone: (([String: Any]) -> Void)?
  /// Whether the phone holds a mirrored copy of the session.
  private(set) var isMirrored = false

  private let store = HKHealthStore()
  private var session: HKWorkoutSession?
  private var builder: HKLiveWorkoutBuilder?
  private(set) var workoutId: String?
  private static let runningKey = "health.workoutId"

  /// Starts the session for [workoutId] as [kind]; whether it runs.
  func start(workoutId: String, kind: SessionKind = .strength) async -> Bool {
    if self.workoutId == workoutId, isRunning { return true }
    guard HKHealthStore.isHealthDataAvailable() else { return false }
    part = 1
    return await begin(workoutId: workoutId, kind: kind)
  }

  /// W12·t: saves the part running and starts the next as [kind], in the
  /// same moment, so the heart rate has no gap. Whether the new part runs.
  func switchTo(_ kind: SessionKind) async -> Bool {
    guard let workoutId, isRunning else { return false }
    guard kind != self.kind else { return true }
    _ = await savePart(at: Date())
    part += 1
    return await begin(workoutId: workoutId, kind: kind)
  }

  private func begin(workoutId: String, kind: SessionKind) async -> Bool {
    let heart = HKQuantityType(.heartRate)
    let energy = HKQuantityType(.activeEnergyBurned)
    let distances: Set<HKQuantityType> = [
      HKQuantityType(.distanceWalkingRunning), HKQuantityType(.distanceCycling),
      HKQuantityType(.distanceSwimming),
    ]
    do {
      try await store.requestAuthorization(
        toShare: Set([HKObjectType.workoutType(), energy, HKSeriesType.workoutRoute()])
          .union(distances),
        read: Set([heart, energy]).union(distances))
      let configuration = kind.configuration
      let session = try HKWorkoutSession(healthStore: store, configuration: configuration)
      let builder = session.associatedWorkoutBuilder()
      builder.dataSource = HKLiveWorkoutDataSource(healthStore: store, workoutConfiguration: configuration)
      builder.delegate = self
      let now = Date()
      session.delegate = self
      session.startActivity(with: now)
      try await builder.beginCollection(at: now)
      self.session = session
      // Without the phone the workout still runs; WatchConnectivity carries it.
      isMirrored = (try? await session.startMirroringToCompanionDevice()) != nil
      self.builder = builder
      self.workoutId = workoutId
      // Kept so a session recovered after a crash knows its workout.
      UserDefaults.standard.set(workoutId, forKey: Self.runningKey)
      self.kind = kind
      meters = 0
      if kind.isOutdoors {
        let route = RouteRecorder(store: store)
        route.start()
        self.route = route
      }
      isRunning = true
      return true
    } catch {
      return false
    }
  }

  /// Ends the session and saves the last part to Health; whether it saved.
  func finish(at end: Date = Date()) async -> Bool {
    defer { reset() }
    return await savePart(at: end)
  }

  private func savePart(at end: Date) async -> Bool {
    guard let session, let builder, let workoutId else { return false }
    session.end()
    let route = self.route
    self.route = nil
    self.session = nil
    self.builder = nil
    isMirrored = false
    do {
      try await builder.endCollection(at: end)
      try await builder.addMetadata([
        HKMetadataKeyExternalUUID: part == 1 ? workoutId : "\(workoutId):\(part)",
        "SoreTodayPart": part,
        "SoreTodayKind": kind.label,
      ])
      guard let workout = try await builder.finishWorkout() else { return false }
      await route?.finish(with: workout)
      return true
    } catch {
      route?.stop()
      return false
    }
  }

  /// Sends [payload] over the mirrored session; whether it went.
  func sendToPhone(_ payload: [String: String]) async -> Bool {
    guard isMirrored, let session,
      let data = try? JSONSerialization.data(withJSONObject: payload)
    else { return false }
    do {
      try await session.sendToRemoteWorkoutSession(data: data)
      return true
    } catch {
      return false
    }
  }

  /// Pause and go on (cardio controls); paused time is not active time.
  func pause() { session?.pause() }
  func resume() { session?.resume() }

  /// Throws the session away without saving.
  func discard() {
    session?.end()
    builder?.discardWorkout()
    reset()
  }

  /// After a crash or a restart watchOS hands back the session that was
  /// running (`handleActiveWorkoutRecovery`). Takes it over, with its
  /// workout id; whether there was one. The phone's state then decides
  /// whether it goes on (docs/watch/protocol.md, "A workout gone quiet").
  func recover() async -> Bool {
    let recovered: HKWorkoutSession? = await withCheckedContinuation { done in
      store.recoverActiveWorkoutSession { session, _ in done.resume(returning: session) }
    }
    guard let recovered else { return false }
    if isRunning {
      // A new session started meanwhile: the old one goes.
      recovered.end()
      recovered.associatedWorkoutBuilder().discardWorkout()
      return false
    }
    recovered.delegate = self
    let builder = recovered.associatedWorkoutBuilder()
    builder.delegate = self
    builder.dataSource = HKLiveWorkoutDataSource(
      healthStore: store, workoutConfiguration: recovered.workoutConfiguration)
    session = recovered
    self.builder = builder
    workoutId = UserDefaults.standard.string(forKey: Self.runningKey) ?? ""
    isRunning = true
    return true
  }

  private func reset() {
    UserDefaults.standard.removeObject(forKey: Self.runningKey)
    session = nil
    builder = nil
    workoutId = nil
    isRunning = false
    isMirrored = false
    heartRate = nil
    meters = 0
    kind = .strength
    part = 1
    route?.stop()
    route = nil
  }
}

extension HealthSession: HKLiveWorkoutBuilderDelegate {
  nonisolated func workoutBuilder(
    _ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>
  ) {
    let heart = HKQuantityType(.heartRate)
    if collectedTypes.contains(heart),
      let quantity = workoutBuilder.statistics(for: heart)?.mostRecentQuantity()
    {
      let bpm = Int(quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute())).rounded())
      Task { @MainActor in
        self.heartRate = bpm
        self.onHeartRate?(bpm)
      }
    }
    let distances = [
      HKQuantityType(.distanceWalkingRunning), HKQuantityType(.distanceCycling),
      HKQuantityType(.distanceSwimming),
    ]
    for type in distances where collectedTypes.contains(type) {
      guard let sum = workoutBuilder.statistics(for: type)?.sumQuantity() else { continue }
      let meters = sum.doubleValue(for: .meter())
      Task { @MainActor in self.meters = meters }
    }
  }

  nonisolated func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}
}

extension HealthSession: HKWorkoutSessionDelegate {
  nonisolated func workoutSession(
    _ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState,
    from fromState: HKWorkoutSessionState, date: Date
  ) {}

  nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {}

  nonisolated func workoutSession(
    _ workoutSession: HKWorkoutSession, didDisconnectFromRemoteDeviceWithError error: Error?
  ) {
    Task { @MainActor in self.isMirrored = false }
  }

  nonisolated func workoutSession(
    _ workoutSession: HKWorkoutSession, didReceiveDataFromRemoteWorkoutSession data: [Data]
  ) {
    let payloads = data.compactMap {
      (try? JSONSerialization.jsonObject(with: $0)) as? [String: Any]
    }
    Task { @MainActor in payloads.forEach { self.onPhone?($0) } }
  }
}
