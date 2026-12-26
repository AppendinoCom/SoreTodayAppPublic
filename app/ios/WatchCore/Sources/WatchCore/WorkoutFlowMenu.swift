import Foundation

/// Phase 3 of the set screen: the long-press menu (W4), time sets (W6),
/// "Warm-ups done" (W7), supersets, the overview (W9) and swaps (W10).
extension WorkoutFlow {
  // MARK: W4 menu

  /// Passes on the exercise on screen and moves to the next one.
  public mutating func skipExercise(now: Date) -> WatchEvent? {
    guard let ref = cursor, let exercise = currentExercise else { return nil }
    for set in exercise.sets {
      skipped.insert(SetRef(exerciseKey: exercise.key, setType: set.type, index: set.index))
    }
    draft = nil
    focus = .none
    moveOnAfterSkip(from: ref)
    return .exerciseSkipped(view.id, key: exercise.key, at: now)
  }

  /// Completes the exercise on screen early (W4): what was logged of it
  /// stays, its open sets are not done, and the flow moves on.
  public mutating func completeExercise(now: Date) -> WatchEvent? {
    guard canCompleteExercise, let ref = cursor, let exercise = currentExercise else {
      return nil
    }
    for set in exercise.sets {
      let open = SetRef(exerciseKey: exercise.key, setType: set.type, index: set.index)
      if !isLogged(open) { skipped.insert(open) }
    }
    draft = nil
    focus = .none
    moveOnAfterSkip(from: ref)
    return .exerciseCompleted(view.id, key: exercise.key, at: now)
  }

  /// "Complete exercise" fits the exercise on screen: a working set of it
  /// is logged and one is still open. With nothing logged it is skipped.
  public var canCompleteExercise: Bool {
    guard let exercise = currentExercise, !exercise.isClosed else { return false }
    let (done, total) = progress(of: exercise)
    return done > 0 && done < total
  }

  /// One more set of the kind on screen; it comes back in the phone's view.
  public func addSet(now: Date) -> WatchEvent? {
    guard let ref = cursor else { return nil }
    return .setAdded(view.id, key: ref.exerciseKey, setType: ref.setType, at: now)
  }

  /// Logs every warm-up of the exercise left open, as suggested (W7), and
  /// goes on to its first working set without a rest.
  public mutating func warmupsDone(now: Date) -> [WatchEvent] {
    guard let exercise = currentExercise else { return [] }
    var events: [WatchEvent] = []
    for set in exercise.sets where set.isWarmup {
      let ref = SetRef(exerciseKey: exercise.key, setType: set.type, index: set.index)
      guard !isLogged(ref), !skipped.contains(ref) else { continue }
      let values = cursor == ref ? (shownValues ?? set.suggested) : set.suggested
      guard !values.isEmpty else { continue }
      localLogs[ref] = values
      events.append(.setLogged(view.id, ref, values, at: now))
    }
    draft = nil
    focus = .none
    if let next = firstOpen(in: exercise.key) {
      cursor = next
      phase = .set
    } else if let ref = cursor {
      moveOnAfterSkip(from: ref)
    }
    return events
  }

  /// Effort (W4): the RIR Done logs with this set; only where the plan
  /// asks for it.
  public mutating func setEffort(_ rir: Int) {
    guard currentSet?.rir != nil, var values = shownValues else { return }
    values.rir = Double(max(0, rir))
    draft = values
  }

  /// The Crown on the rest (W5): [seconds] more, or fewer, never past now.
  /// Returns the change for the phone, whose rest follows.
  @discardableResult
  public mutating func extendRest(by seconds: Int, now: Date) -> WatchEvent? {
    guard case .rest(let endsAt, let next) = phase else { return nil }
    let moved = max(endsAt.addingTimeInterval(TimeInterval(seconds)), now)
    phase = .rest(endsAt: moved, next: next)
    return .restChanged(view.id, endsAt: moved, at: now)
  }

  // MARK: W6 time sets

  /// Start on a set by time: counts up until Done.
  public mutating func startTimer(now: Date) {
    guard case .set = phase, currentSet?.isTimed == true else { return }
    phase = .timing(since: now)
  }

  // MARK: W9 overview and W10 swap

  /// Sets done and planned per exercise, for the overview. An exercise
  /// completed early asks for no more than was done of it.
  public func progress(of exercise: ExerciseView) -> (done: Int, total: Int) {
    let counted = exercise.sets.filter { !$0.isWarmup }
    let done = counted.filter {
      isLogged(SetRef(exerciseKey: exercise.key, setType: $0.type, index: $0.index))
    }
    return (done.count, exercise.completed ? done.count : counted.count)
  }

  /// Does [exerciseId] in place of the exercise on screen (this workout).
  public func swap(to exerciseId: String, now: Date) -> WatchEvent? {
    guard let key = cursor?.exerciseKey else { return nil }
    return .exerciseSwapped(view.id, key: key, to: exerciseId, at: now)
  }

  /// The superset tag of the exercise on screen, `A1`, `A2`…, if it is in one.
  public var supersetTag: String? {
    guard let exercise = currentExercise, let group = exercise.superset else { return nil }
    let members = view.exercises.filter { $0.superset == group }
    guard members.count > 1, let at = members.firstIndex(where: { $0.key == exercise.key })
    else { return nil }
    return "\(group)\(at + 1)"
  }

  // MARK: Helpers

  func firstOpen(in key: String) -> SetRef? {
    guard let exercise = exercise(key), !exercise.isClosed else { return nil }
    return exercise.sets
      .map { SetRef(exerciseKey: key, setType: $0.type, index: $0.index) }
      .first { !isLogged($0) && !skipped.contains($0) }
  }

  /// In a superset the partner exercise comes next: the next member of the
  /// group (round robin) with a set left open; `nil` outside a superset or
  /// when the whole group is done.
  func nextInSuperset(after ref: SetRef) -> SetRef? {
    guard let group = exercise(ref.exerciseKey)?.superset else { return nil }
    let members = view.exercises.filter { $0.superset == group && !$0.isClosed }
    guard members.count > 1, let at = members.firstIndex(where: { $0.key == ref.exerciseKey })
    else { return nil }
    // An exercise's warm-ups lead into its own first working set; the
    // round between the exercises starts after that.
    if set(ref)?.isWarmup == true, let own = firstOpen(in: ref.exerciseKey), own != ref {
      return own
    }
    for step in 1...members.count {
      let member = members[(at + step) % members.count]
      if let open = firstOpen(in: member.key), open != ref { return open }
    }
    return nil
  }

  /// After a swap the exercise's key changes (`slot/exercise`): the set at
  /// the same place of the exercise now in that slot.
  func sameSlot(as ref: SetRef) -> SetRef? {
    guard let slash = ref.exerciseKey.lastIndex(of: "/") else { return nil }
    let slot = ref.exerciseKey[..<slash]
    guard let now = view.exercises.first(where: { $0.key.hasPrefix(slot + "/") }) else {
      return nil
    }
    let moved = SetRef(exerciseKey: now.key, setType: ref.setType, index: ref.index)
    return set(moved) == nil ? firstOpen(in: now.key) : moved
  }

  private mutating func moveOnAfterSkip(from ref: SetRef) {
    guard let next = openAfter(ref) else {
      cursor = nil
      phase = .summary
      return
    }
    let crosses = next.exerciseKey != ref.exerciseKey
    cursor = next
    phase = crosses ? .nextExercise(next) : .set
  }
}
