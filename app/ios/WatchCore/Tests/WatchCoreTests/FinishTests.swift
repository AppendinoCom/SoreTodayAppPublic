import XCTest

@testable import WatchCore

/// The set screen's two starting points and the finish step's wheels
/// (W3, W3·f; docs/watch/protocol.md, `start`, `startChosen`,
/// `crownWeights`).
final class FinishTests: XCTestCase {
  /// On the press's first working set: suggested 32.5 × 8, last 30 × 9.
  private func onWorkingSet() -> WorkoutFlow {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.skipSet(now: t0)
    return flow
  }

  // MARK: Last time and the suggestion

  func testBothAreOfferedAndTheSuggestionIsTheDefault() throws {
    let choice = try XCTUnwrap(onWorkingSet().startChoice)
    XCTAssertEqual(choice.suggested, SetValues(weight: 32.5, reps: 8))
    XCTAssertEqual(choice.last, SetValues(weight: 30, reps: 9))
    XCTAssertTrue(choice.offersBoth)
    XCTAssertEqual(choice.picked, .suggested)
  }

  func testOneTapOnLastTimeStartsFromItAndTellsThePhone() throws {
    var flow = onWorkingSet()
    let event = try XCTUnwrap(flow.chooseStart(.last, now: t0))
    XCTAssertEqual(event.kind, "startChosen")
    XCTAssertEqual(event.exerciseKey, press)
    XCTAssertEqual(event.source, "last")
    XCTAssertTrue(event.json().contains("\"source\":\"last\""))
    XCTAssertEqual(flow.startChoice?.picked, .last)
    XCTAssertEqual(flow.shownValues, SetValues(weight: 30, reps: 9))
    XCTAssertNil(flow.chooseStart(.last, now: t0), "picked already: nothing to send")
  }

  func testThePickHoldsForTheRestOfTheExercise() {
    var flow = onWorkingSet()
    _ = flow.chooseStart(.last, now: t0)
    _ = flow.done(now: t0)
    flow.endRest()
    XCTAssertEqual(flow.shownValues, SetValues(weight: 30, reps: 7))
    _ = flow.chooseStart(.suggested, now: t0)
    XCTAssertEqual(flow.shownValues, SetValues(weight: 32.5, reps: 7, rir: nil))
  }

  func testTheSameValuesShowOneLineAndOfferNoPick() throws {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.jump(to: curl, now: t0)
    let choice = try XCTUnwrap(flow.startChoice)
    XCTAssertTrue(choice.isSame, "12 × 10 both")
    XCTAssertFalse(choice.offersBoth)
    XCTAssertNil(flow.chooseStart(.last, now: t0))
  }

  func testWithoutLastTimeOnlyTheSuggestion() throws {
    var view = phoneView()
    view.exercises[1].sets[0].last = nil
    var flow = WorkoutFlow(view: view)
    _ = flow.jump(to: curl, now: t0)
    let choice = try XCTUnwrap(flow.startChoice)
    XCTAssertNil(choice.last)
    XCTAssertEqual(choice.picked, .suggested)
  }

  func testWithoutASuggestionLastTimeIsTheStart() throws {
    var view = phoneView()
    view.exercises[0].sets[1].suggested = SetValues()
    var flow = WorkoutFlow(view: view)
    _ = flow.skipSet(now: t0)
    let choice = try XCTUnwrap(flow.startChoice)
    XCTAssertNil(choice.suggested)
    XCTAssertEqual(choice.picked, .last)
    XCTAssertEqual(flow.shownValues, SetValues(weight: 30, reps: 9))
  }

  func testThePhonesPickIsTakenWhenItChanges() {
    var flow = onWorkingSet()
    var picked = phoneView()
    picked.exercises[0].start = "last"
    flow.update(picked, now: t0)
    XCTAssertEqual(flow.startChoice?.picked, .last, "picked on the phone, or its echo")
    // Picked back here; a state that still says "last" does not undo it.
    _ = flow.chooseStart(.suggested, now: t0)
    flow.update(picked, now: t0)
    XCTAssertEqual(flow.startChoice?.picked, .suggested)
  }

  func testAnOlderPhoneWithoutStartDecodes() throws {
    let view = phoneView()
    XCTAssertNil(view.exercises[0].start)
    XCTAssertNil(view.exercises[0].startSource)
  }

  // MARK: The finish step

  func testDoneOpensTheWheelsWithTheRepsInFocus() throws {
    var flow = onWorkingSet()
    XCTAssertNil(flow.finish(now: t0), "nothing logged yet")
    XCTAssertEqual(flow.phase, .finish)
    XCTAssertEqual(flow.focus, .reps)
    let wheels = try XCTUnwrap(flow.finishWheels)
    XCTAssertEqual(wheels.weights, [0, 10, 20, 30, 32.5, 35, 40], "the phone's list as it is")
    XCTAssertEqual(wheels.reps?.first, 0)
    XCTAssertTrue(wheels.reps?.contains(8) == true)
    XCTAssertNil(wheels.choices)
  }

  /// One press in the common case: OK without touching anything logs the
  /// reps preselected and the weight the set started from.
  func testOkUntouchedLogsWhatWasPreselected() throws {
    var flow = onWorkingSet()
    _ = flow.finish(now: t0)
    let event = try XCTUnwrap(flow.done(now: t0))
    XCTAssertEqual(event.kind, "setLogged")
    XCTAssertEqual(event.weight, 32.5)
    XCTAssertEqual(event.reps, 8)
    XCTAssertEqual(flow.phase, .rest(endsAt: t0 + 120, next: ref(press, "working", 1)))
  }

  func testTheWeightWheelChangesTheWeightLogged() throws {
    var flow = onWorkingSet()
    _ = flow.chooseStart(.last, now: t0)
    _ = flow.finish(now: t0)
    flow.pickReps(10)
    flow.focusWheel(.weight)
    XCTAssertEqual(flow.focus, .weight)
    flow.pickWeight(35)
    let event = try XCTUnwrap(flow.done(now: t0))
    XCTAssertEqual(event.weight, 35)
    XCTAssertEqual(event.reps, 10)
    XCTAssertEqual(flow.loggedValues(ref(press, "working", 0))?.weight, 35)
  }

  func testNoAddedWeightIsBodyWeight() throws {
    var flow = onWorkingSet()
    _ = flow.finish(now: t0)
    flow.pickWeight(0)
    XCTAssertNil(try XCTUnwrap(flow.done(now: t0)).weight)
  }

  func testAStartingWeightMissingFromAnOlderPhonesListIsAdded() throws {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.finish(now: t0)
    XCTAssertEqual(flow.finishWheels?.weights, [0, 10, 15, 20, 30, 32.5, 35, 40])
  }

  func testABodyweightSetHasOnlyTheRepsWheel() throws {
    var view = phoneView()
    view.exercises[1].crownWeights = []
    view.exercises[1].sets[0].suggested = SetValues(reps: 12)
    var flow = WorkoutFlow(view: view)
    _ = flow.jump(to: curl, now: t0)
    _ = flow.finish(now: t0)
    let wheels = try XCTUnwrap(flow.finishWheels)
    XCTAssertNil(wheels.weights)
    XCTAssertNotNil(wheels.reps)
    flow.pickReps(15)
    XCTAssertEqual(try XCTUnwrap(flow.done(now: t0)).reps, 15)
  }

  func testATimedSetHasNoWheelsAndLogsItsTime() throws {
    var view = phoneView()
    view.exercises[1].sets[0].kind = "time"
    view.exercises[1].sets[0].suggested = SetValues(seconds: 45)
    var flow = WorkoutFlow(view: view)
    _ = flow.jump(to: curl, now: t0)
    XCTAssertNil(flow.finishWheels)
    flow.startTimer(now: t0)
    let event = try XCTUnwrap(flow.finish(now: t0 + 40))
    XCTAssertEqual(event.seconds, 40)
  }

  func testBackLeavesTheSetUnlogged() {
    var flow = onWorkingSet()
    _ = flow.finish(now: t0)
    flow.pickReps(3)
    flow.cancelFinish()
    XCTAssertEqual(flow.phase, .set)
    XCTAssertEqual(flow.shownValues?.reps, 8, "the wheels' change is gone")
    XCTAssertFalse(flow.isLogged(ref(press, "working", 0)))
  }

  func testASetLoggedOnThePhoneMeanwhileMovesOn() {
    var flow = onWorkingSet()
    _ = flow.finish(now: t0)
    var newer = phoneView()
    newer.exercises[0].sets[1].logged = SetValues(weight: 32.5, reps: 8)
    flow.update(newer, now: t0)
    XCTAssertEqual(flow.phase, .set)
    XCTAssertEqual(flow.cursor, ref(press, "working", 1))
  }

  func testTheFinishStepIsNotTakenAwayByTheFocusOrARest() {
    var flow = onWorkingSet()
    _ = flow.finish(now: t0)
    flow.pickReps(6)
    var moved = phoneView()
    moved.current = ref(curl, "working", 0)
    moved.restEndsAt = t0 + 60
    flow.update(moved, now: t0)
    XCTAssertEqual(flow.phase, .finish)
    XCTAssertEqual(flow.cursor, ref(press, "working", 0))
    XCTAssertEqual(flow.shownValues?.reps, 6)
  }
}
