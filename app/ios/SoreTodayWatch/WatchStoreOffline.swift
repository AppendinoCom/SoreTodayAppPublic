import Foundation

/// W15: with no phone in reach the watch starts today's day from the
/// phone's last preview under its own workout id; every event waits in
/// the queue, and the phone makes the workout when they reach it.
extension WatchStore {
  static var snapshotURL: URL {
    FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
      .appendingPathComponent("phone-snapshot.json")
  }

  /// Today's card and preview from the last time the phone was near.
  func loadSnapshot() {
    try? FileManager.default.createDirectory(
      at: Self.snapshotURL.deletingLastPathComponent(), withIntermediateDirectories: true)
    guard let state = PhoneSnapshot.load(from: Self.snapshotURL) else { return }
    if today == nil { setToday(state.today) }
    setPreview(state.preview)
  }

  func startAlone(from preview: WorkoutView) {
    let id = UUID().uuidString.lowercased()
    let started = WorkoutFlow.startedAlone(from: preview, id: id, now: now())
    markLocal(id)
    setFlow(started)
    send(.workoutStarted(id, day: preview.day, at: now()))
    startHealthAlone(for: id)
  }

  /// While the phone does not have the workout started here yet, its
  /// states (no workout, or another one) leave it alone. Whether [state]
  /// was passed over.
  func keepsLocalWorkout(over state: PhoneState) -> Bool {
    guard localWorkoutId != nil, let flow else { return false }
    if let workout = state.workout, flow.isSame(as: workout) {
      markLocal(nil)
      if workout.id != flow.view.id {
        // Merged into the phone's workout: from now on that is the one.
        setFlow(WorkoutFlow(view: workout))
        return true
      }
      return false
    }
    return true
  }
}
