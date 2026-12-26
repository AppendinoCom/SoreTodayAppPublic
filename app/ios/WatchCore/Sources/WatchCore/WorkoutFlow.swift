import Foundation

/// Which wheel of the finish step the Digital Crown turns (W3·f): the
/// reps at first, the weight (or load) after a tap on it.
public enum CrownFocus: Hashable {
  case none, reps, weight
}

/// The screen the workout is on.
public enum FlowPhase: Equatable {
  /// W3: the set on screen.
  case set
  /// W5: resting until `endsAt`; the set after it is `next` (nil: none).
  case rest(endsAt: Date, next: SetRef?)
  /// W8: the next exercise waits for Start.
  case nextExercise(SetRef)
  /// W6: a set by time is running since `since`.
  case timing(since: Date)
  /// W3·f: the set is done; the wheels say what it came to, OK logs it.
  case finish
  /// W11: every set is done or passed; the workout can be finished.
  case summary
}

/// A workout on the watch: the phone's view of it plus what the lifter did
/// here and has not seen come back yet. Pure: every change is a call, time
/// is passed in, and the events for the phone are returned.
public struct WorkoutFlow: Equatable {
  public internal(set) var view: WorkoutView
  public internal(set) var cursor: SetRef?
  public internal(set) var phase: FlowPhase = .set
  public internal(set) var focus: CrownFocus = .none
  /// Values set on the finish step's wheels for the set on screen.
  public internal(set) var draft: SetValues?
  /// Exercises whose sets start from last time (W3, `StartSource.last`),
  /// picked here or on the phone; the others start from the suggestion.
  public internal(set) var lastTimeKeys: Set<String> = []
  /// Sets whose phone-typed values the lifter set aside here, for the
  /// suggestion or last time; until the phone's typing changes.
  public internal(set) var enteredAside: Set<SetRef> = []
  /// Sets logged here, until the phone's view has them.
  public internal(set) var localLogs: [SetRef: SetValues] = [:]
  /// Sets passed over here; nothing is logged for them.
  public internal(set) var skipped: Set<SetRef> = []
  /// The end of the phone's running rest as last taken from its view
  /// (`followPhoneRest`): the same rest is not taken twice, so a Skip here
  /// holds until the phone has it too.
  public internal(set) var phoneRest: Date?
  /// Where a rest the phone started comes back to (the set or the next
  /// exercise on screen when it began); `nil` for a rest after Done here.
  public internal(set) var restReturn: FlowPhase?
  /// The rest on screen is the phone's (taken from its view, or the one
  /// after Done here once the phone has it too): it ends when the phone's
  /// does.
  public internal(set) var restFollowsPhone = false

  public init(view: WorkoutView) {
    self.view = view
    cursor = view.current ?? WorkoutFlow(bare: view).openAfter(nil)
    phase = cursor == nil ? .summary : .set
  }

  public static func == (a: WorkoutFlow, b: WorkoutFlow) -> Bool {
    a.view == b.view && a.cursor == b.cursor && a.phase == b.phase && a.focus == b.focus
      && a.draft == b.draft && a.localLogs == b.localLogs && a.skipped == b.skipped
      && a.lastTimeKeys == b.lastTimeKeys && a.enteredAside == b.enteredAside
      && a.phoneRest == b.phoneRest && a.restReturn == b.restReturn
      && a.restFollowsPhone == b.restFollowsPhone
  }

  // MARK: Reading

  public func exercise(_ key: String) -> ExerciseView? {
    view.exercises.first { $0.key == key }
  }

  public func set(_ ref: SetRef) -> SetView? {
    exercise(ref.exerciseKey)?.sets.first { $0.type == ref.setType && $0.index == ref.index }
  }

  public var currentExercise: ExerciseView? { cursor.flatMap { exercise($0.exerciseKey) } }
  public var currentSet: SetView? { cursor.flatMap(set) }

  /// What Done logs now: the finish step's wheels, else what the set
  /// starts from (`upcomingValues`).
  public var shownValues: SetValues? {
    guard let ref = cursor, set(ref) != nil else { return nil }
    return draft ?? upcomingValues(ref)
  }

  /// The weight of the last set logged today before [ref] in its exercise:
  /// what a set without a suggestion starts from, so that a first time on
  /// an exercise does not read as body weight after a weighed set.
  func weightLoggedBefore(_ ref: SetRef) -> Double? {
    guard let exercise = exercise(ref.exerciseKey) else { return nil }
    var weight: Double?
    for set in exercise.sets {
      let other = SetRef(exerciseKey: ref.exerciseKey, setType: set.type, index: set.index)
      if other == ref { break }
      if let logged = loggedValues(other)?.weight, logged > 0 { weight = logged }
    }
    return weight
  }

  public func isLogged(_ ref: SetRef) -> Bool {
    localLogs[ref] != nil || set(ref)?.logged != nil
  }

  /// The values logged for [ref], here or on the phone.
  public func loggedValues(_ ref: SetRef) -> SetValues? {
    localLogs[ref] ?? set(ref)?.logged
  }

  // MARK: The phone's view

  /// Takes a newer view from the phone. The set on screen stays unless it
  /// was logged meanwhile (on the phone): then the flow moves on. When the
  /// phone's focus moved to another exercise, the watch goes there
  /// (`followPhoneFocus`).
  public mutating func update(_ newer: WorkoutView, now: Date) {
    followView(newer, now: now)
    followPhoneRest(now: now)
  }

  private mutating func followView(_ newer: WorkoutView, now: Date) {
    let before = view.current
    let old = view
    view = newer
    followPhoneStarts(from: old)
    followPhoneEntered(from: old)
    localLogs = localLogs.filter { set($0.key)?.logged == nil && set($0.key) != nil }
    // The lifter moved to another exercise on the phone: the watch follows.
    if followPhoneFocus(changedFrom: before) { return }
    // The exercise waiting for Start was closed on the phone: the next one.
    if case .nextExercise(let waiting) = phase, exercise(waiting.exerciseKey)?.isClosed == true {
      if let next = openAfter(waiting) {
        cursor = next
        phase = .nextExercise(next)
      } else {
        cursor = nil
        phase = .summary
      }
      return
    }
    guard phase == .set || phase == .finish, let ref = cursor else {
      if cursor == nil, case .summary = phase, let open = openAfter(nil) {
        cursor = open
        phase = .set
      }
      return
    }
    if set(ref) == nil, let moved = sameSlot(as: ref) {
      cursor = moved
      phase = .set
      draft = nil
      focus = .none
      return
    }
    // Logged meanwhile, or its exercise completed early or skipped there.
    if set(ref) == nil || isLogged(ref) || exercise(ref.exerciseKey)?.isClosed == true {
      draft = nil
      focus = .none
      moveOn(from: ref, now: now, rest: false)
    }
  }

  // MARK: The set screen

  /// Logs the values shown and moves on: OK on the finish step, Done on a
  /// set without wheels or a running set by time (see `finish`). Returns
  /// the event to send.
  public mutating func done(now: Date) -> WatchEvent? {
    guard let ref = cursor, var values = shownValues else { return nil }
    switch phase {
    case .set, .finish: break
    case .timing(let since): values.seconds = max(1, Int(now.timeIntervalSince(since).rounded()))
    default: return nil
    }
    guard !values.isEmpty else { return nil }
    localLogs[ref] = values
    draft = nil
    focus = .none
    moveOn(from: ref, now: now, rest: true)
    return .setLogged(view.id, ref, values, at: now)
  }

  public mutating func skipSet(now: Date) -> WatchEvent? {
    guard case .set = phase, let ref = cursor else { return nil }
    skipped.insert(ref)
    draft = nil
    focus = .none
    moveOn(from: ref, now: now, rest: false)
    return .setSkipped(view.id, ref, at: now)
  }

  // MARK: Rest and next exercise

  /// The rest is over (its time ran out, or Skip). The set after it is
  /// looked up again: the phone may have logged it meanwhile.
  public mutating func endRest() {
    guard case .rest = phase else { return }
    restFollowsPhone = false
    if let back = restReturn {
      restReturn = nil
      // A rest the phone started goes back to the set it interrupted,
      // unless that was logged or passed meanwhile.
      if let ref = cursor, isOpen(ref) {
        phase = back
        return
      }
    }
    guard let next = openAfter(cursor) else {
      phase = .summary
      cursor = nil
      return
    }
    let crosses = next.exerciseKey != cursor?.exerciseKey
    cursor = next
    phase = crosses ? .nextExercise(next) : .set
  }

  /// W8 Start: the next exercise's first set.
  public mutating func startNextExercise() {
    guard case .nextExercise(let ref) = phase else { return }
    cursor = ref
    phase = .set
  }

  // MARK: Moving on

  private mutating func moveOn(from ref: SetRef, now: Date, rest: Bool) {
    restReturn = nil
    restFollowsPhone = false
    let next = openAfter(ref)
    let restSeconds = rest ? (set(ref)?.rest ?? 0) : 0
    if restSeconds > 0 {
      phase = .rest(endsAt: now.addingTimeInterval(TimeInterval(restSeconds)), next: next)
    } else if let next {
      let crosses = next.exerciseKey != ref.exerciseKey
      cursor = next
      phase = crosses ? .nextExercise(next) : .set
    } else {
      cursor = nil
      phase = .summary
    }
  }

  /// The first open set after [ref]: later in its exercise, then the next
  /// exercises, then anything left open from the start. Sets of an
  /// exercise skipped or completed early are not open.
  func openAfter(_ ref: SetRef?) -> SetRef? {
    if let ref, let partner = nextInSuperset(after: ref) { return partner }
    let closed = Set(view.exercises.filter(\.isClosed).map(\.key))
    let all = view.exercises.flatMap { exercise in
      exercise.sets.map { SetRef(exerciseKey: exercise.key, setType: $0.type, index: $0.index) }
    }
    let start = ref.flatMap { all.firstIndex(of: $0) }.map { $0 + 1 } ?? 0
    let isOpen = { (r: SetRef) in
      !closed.contains(r.exerciseKey) && !self.isLogged(r) && !self.skipped.contains(r) && r != ref
    }
    return all[start...].first(where: isOpen) ?? all[..<min(start, all.count)].first(where: isOpen)
  }

  private init(bare view: WorkoutView) {
    self.view = view
  }

  static func nearestIndex(of weight: Double, in weights: [Double]) -> Int {
    var best = 0
    for (i, w) in weights.enumerated() where abs(w - weight) < abs(weights[best] - weight) {
      best = i
    }
    return best
  }
}
