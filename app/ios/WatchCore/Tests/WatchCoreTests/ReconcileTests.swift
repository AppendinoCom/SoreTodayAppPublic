import XCTest

@testable import WatchCore

/// The phone is the source of truth (docs/watch/protocol.md,
/// "Reconciling"): the watch follows, opens or ends its workout by the
/// phone's latest state, and drops late copies of older ones.
final class ReconcileTests: XCTestCase {
  private func idle(finishedId: String? = nil, rev: Int64? = nil) -> PhoneState {
    PhoneState(workout: nil, finishedId: finishedId, rev: rev)
  }

  private func open(_ view: WorkoutView = phoneView(), rev: Int64? = nil) -> PhoneState {
    PhoneState(workout: view, rev: rev)
  }

  /// The fixture's workout started at 17:00; an hour later it is old.
  private let late = phoneView().startedAt.addingTimeInterval(3600)

  private func reconcile(
    _ flow: WorkoutFlow?, with state: PhoneState, asked: Bool = false, now: Date? = nil
  ) -> Reconciliation {
    WorkoutFlow.reconcile(flow, with: state, asked: asked, now: now ?? late)
  }

  private func logged(_ view: WorkoutView) -> WorkoutView {
    var view = view
    view.exercises[0].sets[0].logged = SetValues(weight: 15, reps: 8)
    return view
  }

  // MARK: Decoding

  func testReadsTheRevisionAndTheFinishedWorkout() throws {
    let json = """
      {"v":1,"type":"state","sentAt":"2026-12-09T17:00:00.000Z","workout":null,
       "today":null,"finishedId":"w1","rev":1796500000123}
      """
    let state = try XCTUnwrap(PhoneState.decode(json))
    XCTAssertNil(state.workout)
    XCTAssertEqual(state.finishedId, "w1")
    XCTAssertEqual(state.rev, 1_796_500_000_123)
  }

  // MARK: Stale states

  func testDropsAStateOlderThanTheLastOne() {
    var gate = StateGate()
    XCTAssertTrue(gate.admits(idle(rev: 200)))
    // A late copy of the "exercise X" state sent before the idle one.
    XCTAssertFalse(gate.admits(open(rev: 100)))
    XCTAssertFalse(gate.admits(idle(rev: 200)), "the same state over another channel")
    XCTAssertTrue(gate.admits(open(rev: 201)))
    XCTAssertEqual(gate.lastRev, 201)
  }

  func testTakesAStateWithoutARevision() {
    var gate = StateGate(lastRev: 500)
    XCTAssertTrue(gate.admits(idle()))
    XCTAssertEqual(gate.lastRev, 500)
  }

  func testTakesAMuchOlderStateAsAPhoneClockSetBack() {
    var gate = StateGate(lastRev: 10_000_000)
    XCTAssertTrue(gate.admits(idle(rev: 10_000_000 - StateGate.clockSlack)))
  }

  func testTheStaleStateCannotBringTheWorkoutBack() {
    var gate = StateGate()
    var flow: WorkoutFlow? = WorkoutFlow(view: phoneView())
    for state in [idle(rev: 2), open(rev: 1)] where gate.admits(state) {
      if case .end = reconcile(flow, with: state) { flow = nil }
    }
    XCTAssertNil(flow)
    XCTAssertEqual(reconcile(flow, with: idle(rev: 3)), .idle)
  }

  // MARK: Ending

  func testAWorkoutThrownAwayOnThePhoneIsDiscarded() {
    let flow = WorkoutFlow(view: logged(phoneView()))
    XCTAssertEqual(reconcile(flow, with: idle()), .end(.discarded))
    XCTAssertEqual(
      reconcile(flow, with: idle(finishedId: "older")), .end(.discarded))
  }

  func testAWorkoutFinishedOnThePhoneIsFinished() {
    let flow = WorkoutFlow(view: phoneView())
    XCTAssertEqual(reconcile(flow, with: idle(finishedId: "w1")), .end(.finished))
    var done = phoneView()
    done.finished = true
    XCTAssertEqual(reconcile(flow, with: open(done)), .end(.finished))
  }

  func testNothingOnEitherSideIsIdle() {
    XCTAssertEqual(reconcile(nil, with: idle(finishedId: "w1")), .idle)
  }

  // MARK: Following and opening

  func testFollowsTheSameWorkout() {
    let flow = WorkoutFlow(view: phoneView())
    let newer = logged(phoneView())
    XCTAssertEqual(reconcile(flow, with: open(newer)), .follow(newer))
  }

  func testOpensAWorkoutStartedOnThePhoneOnceSomethingIsDone() {
    let trained = logged(phoneView())
    XCTAssertEqual(reconcile(nil, with: open(trained)), .open(trained, ending: nil))
  }

  /// W16: Start on the iPhone puts the watch on the first set at once,
  /// with nothing logged yet, even with the watch app already open.
  func testAWorkoutJustStartedOnThePhoneOpensAtOnce() {
    let start = phoneView().startedAt
    let soon = start.addingTimeInterval(3)
    XCTAssertEqual(reconcile(nil, with: open(), now: soon), .open(phoneView(), ending: nil))
    XCTAssertNil(open().waitingWorkout(at: soon))
    XCTAssertTrue(phoneView().goesToWatch(at: start.addingTimeInterval(4 * 60)))
    XCTAssertFalse(phoneView().goesToWatch(at: start.addingTimeInterval(WorkoutView.freshStart)))
  }

  /// The phone threw away a workout it had just started, before any set:
  /// the watch ends it and drops its Health session (nothing is saved).
  func testAWorkoutDiscardedBeforeTheFirstSetIsDropped() {
    let soon = phoneView().startedAt.addingTimeInterval(3)
    guard case .open(let view, _) = reconcile(nil, with: open(), now: soon) else {
      return XCTFail("opens at once")
    }
    let flow = WorkoutFlow(view: view)
    XCTAssertFalse(flow.hasLogged)
    XCTAssertEqual(reconcile(flow, with: idle(), now: soon), .end(.discarded))
    // Thrown away while its Health session was still starting.
    XCTAssertTrue(WorkoutFlow.keepsStartedSession(flow, workoutId: "w1"))
    XCTAssertFalse(WorkoutFlow.keepsStartedSession(nil, workoutId: "w1"))
  }

  /// An old workout only opened on the phone (the watch came into reach
  /// long after) does not take over the watch: Start offers to follow it.
  func testAnOldWorkoutOnlyOpenedOnThePhoneWaits() {
    XCTAssertFalse(phoneView().hasWork)
    XCTAssertEqual(reconcile(nil, with: open()), .idle)
    XCTAssertEqual(open().waitingWorkout(at: late), phoneView())
    XCTAssertNil(open(logged(phoneView())).waitingWorkout(at: late))
    XCTAssertNil(idle().waitingWorkout(at: late))
  }

  func testASkippedOrCompletedExerciseIsWork() {
    var skipped = phoneView()
    skipped.exercises[1].skipped = true
    XCTAssertTrue(skipped.hasWork)
    var completed = phoneView()
    completed.exercises[0].completedFlag = true
    XCTAssertTrue(completed.hasWork)
    XCTAssertEqual(reconcile(nil, with: open(skipped)), .open(skipped, ending: nil))
  }

  func testAWorkoutTheWatchAskedForOpensAtOnce() {
    XCTAssertEqual(
      reconcile(nil, with: open(), asked: true), .open(phoneView(), ending: nil))
  }

  func testAWorkoutThatOpensOnCardioOpensAtOnce() {
    var cardio = phoneView()
    cardio.exercises[0].cardio = CardioView(modality: "run", activity: "running", location: "outdoor")
    XCTAssertFalse(cardio.hasWork)
    XCTAssertEqual(reconcile(nil, with: open(cardio)), .open(cardio, ending: nil))
  }

  func testAnotherWorkoutSetsTheOldOneAside() {
    var cardio = phoneView()
    cardio.id = "w2"
    cardio = logged(cardio)
    let untouched = WorkoutFlow(view: phoneView())
    XCTAssertEqual(
      reconcile(untouched, with: open(cardio)),
      .open(cardio, ending: .setAside(keepsHealth: false)))
    var trained = WorkoutFlow(view: phoneView())
    _ = trained.done(now: t0)
    XCTAssertEqual(
      reconcile(trained, with: open(cardio)),
      .open(cardio, ending: .setAside(keepsHealth: true)))
    var finishedFirst = open(cardio)
    finishedFirst.finishedId = "w1"
    XCTAssertEqual(
      reconcile(untouched, with: finishedFirst), .open(cardio, ending: .finished))
  }

  func testAnotherWorkoutOnlyOpenedEndsTheOldOneAndWaits() {
    var other = phoneView()
    other.id = "w2"
    var trained = WorkoutFlow(view: phoneView())
    _ = trained.done(now: t0)
    XCTAssertEqual(
      reconcile(trained, with: open(other)), .end(.setAside(keepsHealth: true)))
    var finishedFirst = open(other)
    finishedFirst.finishedId = "w1"
    XCTAssertEqual(reconcile(trained, with: finishedFirst), .end(.finished))
  }

  // MARK: Reset on the phone

  func testAResetWorkoutStartsOverWhereThePhoneIs() {
    // The watch is on the curls after the press was logged on the phone.
    var flow = WorkoutFlow(view: logged(phoneView()))
    _ = flow.jump(to: curl, now: t0)
    XCTAssertEqual(flow.currentExercise?.name, "Curl")
    let reset = phoneView()
    XCTAssertTrue(flow.isStartedOver(by: reset))
    XCTAssertEqual(reconcile(flow, with: open(reset)), .follow(reset))
    let restarted = WorkoutFlow(view: reset)
    XCTAssertEqual(restarted.cursor, ref(press, "warmup", 0))
  }

  func testALoggedSetIsNoReset() {
    let flow = WorkoutFlow(view: phoneView())
    XCTAssertFalse(flow.isStartedOver(by: logged(phoneView())))
    XCTAssertFalse(WorkoutFlow(view: logged(phoneView())).isStartedOver(by: logged(phoneView())))
  }
}

/// A Health session the watch recovered after a crash, and a workout the
/// lifter stopped following on the watch.
final class RecoveredSessionTests: XCTestCase {
  func testARecoveredSessionOfTheOpenWorkoutGoesOn() {
    XCTAssertNil(PhoneState(workout: phoneView()).ending(ofSession: "w1"))
  }

  func testARecoveredSessionOfAWorkoutThePhoneFinishedIsKept() {
    XCTAssertEqual(PhoneState(finishedId: "w1").ending(ofSession: "w1"), .finished)
  }

  func testARecoveredSessionOfAWorkoutThePhoneHasNoMoreIsDropped() {
    XCTAssertEqual(PhoneState().ending(ofSession: "w1"), .discarded)
    var other = phoneView()
    other.id = "w2"
    XCTAssertEqual(PhoneState(workout: other).ending(ofSession: "w1"), .discarded)
  }

  func testAWorkoutStoppedOnTheWatchDoesNotOpenAgain() {
    let state = PhoneState(workout: phoneView(), finishedId: "w0", rev: 5)
    let hidden = state.hiding(["w1"])
    XCTAssertNil(hidden.workout)
    XCTAssertEqual(hidden.finishedId, "w0")
    XCTAssertEqual(
      WorkoutFlow.reconcile(nil, with: hidden, now: phoneView().startedAt), .idle)
    XCTAssertEqual(state.hiding(["w9"]), state)
  }
}
