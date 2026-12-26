import WatchKit

/// Phase 3 actions: the set menu (W4), time sets (W6), "Warm-ups done"
/// (W7), the overview (W9), swaps (W10) and the Crown on the rest (W5).
extension WatchStore {
  func skipExercise() { mutate { $0.skipExercise(now: now()) } }

  func completeExercise() { mutate { $0.completeExercise(now: now()) } }

  func addSet() { mutate { $0.addSet(now: now()) } }

  func warmupsDone() {
    mutateAll { $0.warmupsDone(now: now()) }
    WKInterfaceDevice.current().play(.success)
  }

  func setEffort(_ rir: Int) {
    mutate {
      $0.setEffort(rir)
      return nil
    }
  }

  func startTimer() {
    mutate {
      $0.startTimer(now: now())
      return nil
    }
    WKInterfaceDevice.current().play(.start)
  }

  func jump(to key: String) {
    cancelRestTimers()
    mutate { $0.jump(to: key, now: now()) }
  }

  func swap(to exerciseId: String) { mutate { $0.swap(to: exerciseId, now: now()) } }

  func extendRest(by seconds: Int) {
    mutate { $0.extendRest(by: seconds, now: now()) }
    scheduleRestHaptics()
  }
}
