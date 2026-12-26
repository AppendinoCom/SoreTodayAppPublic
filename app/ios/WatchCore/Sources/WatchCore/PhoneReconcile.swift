import Foundation

/// Lets through only states newer than the last one taken
/// (docs/watch/protocol.md, "Reconciling"). The phone sends each state
/// over up to three channels that may arrive in any order; a late copy of
/// an older state must not bring back a workout the phone has ended.
public struct StateGate: Equatable {
  /// A state this much older than the last one is no late copy but a
  /// phone whose clock went back: it is taken.
  public static let clockSlack: Int64 = 10 * 60 * 1000

  public private(set) var lastRev: Int64?

  public init(lastRev: Int64? = nil) { self.lastRev = lastRev }

  /// Whether [state] is to be applied; remembers its revision when it is.
  /// A state without one (an older phone) is always taken.
  public mutating func admits(_ state: PhoneState) -> Bool {
    guard let rev = state.rev else { return true }
    if let lastRev, rev <= lastRev, lastRev - rev < Self.clockSlack { return false }
    lastRev = rev
    return true
  }
}

/// How a workout on the watch ends when the phone no longer has it open.
public enum WorkoutEnding: Equatable {
  /// Finished on the phone: the summary shows and Health keeps it.
  case finished
  /// Thrown away or deleted on the phone: Health drops it, no summary.
  case discarded
  /// Another workout took its place on the phone: Health keeps what was
  /// done ([keepsHealth]: anything was logged), without a summary.
  case setAside(keepsHealth: Bool)
}

/// What the watch does with a state from the phone.
public enum Reconciliation: Equatable {
  /// No workout on either side.
  case idle
  /// The phone's workout is the watch's: take its newer view.
  case follow(WorkoutView)
  /// The phone's workout is new to the watch; the one it had, if any,
  /// ends as [ending].
  case open(WorkoutView, ending: WorkoutEnding?)
  /// The phone has no workout open: the watch's ends as [ending].
  case end(WorkoutEnding)
}

extension WorkoutFlow {
  /// The phone is the source of truth: what [state] makes of the watch's
  /// workout ([flow], `nil` for none). A workout the watch started alone
  /// and the phone does not have yet is handled before this
  /// (`keepsLocalWorkout`).
  ///
  /// A workout new to the watch is taken up at once while it is fresh
  /// (`goesToWatch`: Start on the iPhone puts the watch on the first set),
  /// later once something was done in it, or when the watch [asked] for
  /// it (Start on the watch). An old untouched one (the watch came into
  /// reach long after) leaves the watch on Start
  /// (`PhoneState.waitingWorkout`). [now] is the watch's clock.
  public static func reconcile(
    _ flow: WorkoutFlow?, with state: PhoneState, asked: Bool = false, now: Date
  ) -> Reconciliation {
    let open = state.workout.flatMap { $0.finished ? nil : $0 }
    let takes = { (view: WorkoutView) in asked || view.goesToWatch(at: now) }
    guard let flow else {
      return open.flatMap { takes($0) ? .open($0, ending: nil) : nil } ?? .idle
    }
    let finished =
      state.finishedId == flow.view.id
      || (state.workout?.finished == true && state.workout?.id == flow.view.id)
    guard let open else { return .end(finished ? .finished : .discarded) }
    if flow.isSame(as: open) { return .follow(open) }
    let ending: WorkoutEnding = finished ? .finished : .setAside(keepsHealth: flow.hasLogged)
    return takes(open) ? .open(open, ending: ending) : .end(ending)
  }

  /// Whether a Health session that has just started for [workoutId] is
  /// still wanted: the watch still holds that workout ([flow]). Starting
  /// takes a moment; a workout the phone threw away meanwhile (Start, then
  /// Discard at once) must not leave a session running, and is dropped
  /// without saving anything to Health.
  public static func keepsStartedSession(_ flow: WorkoutFlow?, workoutId: String) -> Bool {
    flow?.view.id == workoutId
  }

  /// Whether any set of this workout was logged, here or on the phone.
  public var hasLogged: Bool {
    !localLogs.isEmpty || view.exercises.contains { $0.sets.contains { $0.logged != nil } }
  }

  /// Whether [newer] is this workout started over on the phone (Reset):
  /// the phone had sets logged and now has none.
  public func isStartedOver(by newer: WorkoutView) -> Bool {
    let had = view.exercises.contains { $0.sets.contains { $0.logged != nil } }
    let has = newer.exercises.contains { $0.sets.contains { $0.logged != nil } }
    return newer.id == view.id && had && !has
  }
}

extension WorkoutView {
  /// Whether the lifter did anything in it: a set logged, an exercise
  /// skipped or completed. The rule of the phone's Live Activity
  /// (`LiveActivityRules.hasWork` in the Runner), on the same state.
  public var hasWork: Bool {
    exercises.contains { $0.isClosed || $0.sets.contains { $0.logged != nil } }
  }

  /// How long after its start a workout opened on the iPhone comes to the
  /// watch untouched (W16); the phone's `WatchWorkout.freshStart`.
  public static let freshStart: TimeInterval = 5 * 60

  /// Whether the watch takes this workout up from the phone by itself at
  /// [now]: while it is fresh, so Start on the iPhone puts the watch on the
  /// first set, and later once it has work or opens on cardio. The phone's
  /// `WatchWorkout.goesToWatch` is the same rule.
  public func goesToWatch(at now: Date) -> Bool {
    opensByItself || now.timeIntervalSince(startedAt) < Self.freshStart
  }

  /// Whether the watch takes this workout up from the phone at any age:
  /// once it has work, or at once when it opens on cardio (W12), which the
  /// watch runs as its own session from the start.
  public var opensByItself: Bool {
    if hasWork { return true }
    let key = current?.exerciseKey
    let first = exercises.first { $0.key == key } ?? exercises.first { !$0.isClosed }
    return first?.cardio != nil
  }
}

extension PhoneState {
  /// The phone's open workout the watch does not take up by itself at
  /// [now]: no longer fresh, nothing done in it. Start shows it, and
  /// Follow opens it.
  public func waitingWorkout(at now: Date) -> WorkoutView? {
    guard let workout, !workout.finished, !workout.goesToWatch(at: now) else { return nil }
    return workout
  }

  /// What a Health session left running with no workout on the watch (a
  /// session recovered after a crash or a restart, for [sessionId]) comes
  /// to by this state: `nil` while the phone still has that workout open
  /// (the watch opens it and keeps the session), else how it ends.
  public func ending(ofSession sessionId: String) -> WorkoutEnding? {
    if let workout, !workout.finished, workout.id == sessionId { return nil }
    return finishedId == sessionId || workout?.id == sessionId ? .finished : .discarded
  }

  /// This state with the phone's open workout left out when the lifter
  /// stopped following it on the watch ([stopped] ids): the watch shows
  /// Start for it, and does not start Health again.
  public func hiding(_ stopped: Set<String>) -> PhoneState {
    guard let workout, stopped.contains(workout.id) else { return self }
    var hidden = self
    hidden.workout = nil
    return hidden
  }
}
