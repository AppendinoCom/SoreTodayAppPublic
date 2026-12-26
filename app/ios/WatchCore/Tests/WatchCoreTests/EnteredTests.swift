import XCTest

@testable import WatchCore

/// Values typed into the phone's row of a set before it is ticked
/// (docs/watch/protocol.md, `entered`): the set starts from them.
final class EnteredTests: XCTestCase {
  /// The press's first working set (suggested 32.5 × 8, last 30 × 9) on
  /// screen, with [typed] entered on the phone for it.
  private func onWorkingSet(typed: SetValues?) -> WorkoutFlow {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.skipSet(now: t0)
    flow.update(typing(typed), now: t0)
    return flow
  }

  private func typing(_ typed: SetValues?, set: Int = 1) -> WorkoutView {
    var view = phoneView()
    view.exercises[0].sets[set].entered = typed
    return view
  }

  func testATypedValueIsTheTargetAndSaysWhereItComesFrom() throws {
    let flow = onWorkingSet(typed: SetValues(weight: 35, reps: 6))
    XCTAssertEqual(flow.shownValues, SetValues(weight: 35, reps: 6))
    let choice = try XCTUnwrap(flow.startChoice)
    XCTAssertTrue(choice.usesEntered)
    XCTAssertEqual(choice.suggested, SetValues(weight: 32.5, reps: 8), "still there")
    XCTAssertTrue(flow.canSetEnteredAside)
  }

  func testOnlyAWeightTypedKeepsTheRepsTheSetStartsFrom() {
    var flow = onWorkingSet(typed: SetValues(weight: 35))
    XCTAssertEqual(flow.shownValues, SetValues(weight: 35, reps: 8))
    _ = flow.chooseStart(.last, now: t0)
    XCTAssertEqual(flow.shownValues, SetValues(weight: 35, reps: 9), "the pick fills the rest")
  }

  func testDoneLogsTheTypedValues() throws {
    var flow = onWorkingSet(typed: SetValues(weight: 36.25, reps: 6))
    XCTAssertNil(flow.finish(now: t0))
    let wheels = try XCTUnwrap(flow.finishWheels)
    XCTAssertTrue(wheels.weights?.contains(36.25) ?? false, "off the grid, still on the wheel")
    XCTAssertEqual(flow.draft, SetValues(weight: 36.25, reps: 6))
    let event = try XCTUnwrap(flow.done(now: t0))
    XCTAssertEqual(event.kind, "setLogged")
    XCTAssertTrue(event.json().contains("\"weight\":36.25"))
    XCTAssertTrue(event.json().contains("\"reps\":6"))
  }

  func testClearedOnThePhoneTheSetStartsFromTheSuggestionAgain() {
    var flow = onWorkingSet(typed: SetValues(weight: 35, reps: 6))
    flow.update(typing(nil), now: t0)
    XCTAssertEqual(flow.shownValues, SetValues(weight: 32.5, reps: 8))
    XCTAssertEqual(flow.startChoice?.usesEntered, false)
    XCTAssertEqual(flow.startChoice?.offersBoth, true)
  }

  func testTypedForALaterSetLeavesTheCurrentOneAlone() {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.skipSet(now: t0)
    flow.update(typing(SetValues(weight: 40, reps: 5), set: 2), now: t0)
    XCTAssertEqual(flow.shownValues, SetValues(weight: 32.5, reps: 8))
    XCTAssertEqual(flow.upcomingValues(ref(press, "working", 1))?.weight, 40, "that set has it")
  }

  func testTheTypedValueWinsOverAPickForItsSetOnly() {
    var view = typing(SetValues(weight: 35, reps: 6))
    view.exercises[0].start = "last"
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.skipSet(now: t0)
    flow.update(view, now: t0)
    XCTAssertEqual(flow.shownValues, SetValues(weight: 35, reps: 6))
    _ = flow.done(now: t0)
    flow.endRest()
    XCTAssertEqual(flow.shownValues, SetValues(weight: 30, reps: 7), "the next set: last time")
  }

  func testSetAsideShowsBothAndGoesBack() throws {
    var flow = onWorkingSet(typed: SetValues(weight: 35, reps: 6))
    flow.setEnteredAside()
    let choice = try XCTUnwrap(flow.startChoice)
    XCTAssertFalse(choice.usesEntered)
    XCTAssertTrue(choice.enteredAside)
    XCTAssertTrue(choice.offersBoth)
    XCTAssertEqual(flow.shownValues, SetValues(weight: 32.5, reps: 8))
    flow.useEntered()
    XCTAssertEqual(flow.shownValues, SetValues(weight: 35, reps: 6))
  }

  func testTypedAgainOnThePhoneComesBackFromAside() {
    var flow = onWorkingSet(typed: SetValues(weight: 35, reps: 6))
    flow.setEnteredAside()
    flow.update(typing(SetValues(weight: 35, reps: 6)), now: t0)
    XCTAssertEqual(flow.shownValues?.weight, 32.5, "the same typing: still aside")
    flow.update(typing(SetValues(weight: 37.5, reps: 6)), now: t0)
    XCTAssertEqual(flow.shownValues, SetValues(weight: 37.5, reps: 6))
  }

  func testNothingToSetAsideWhenTheTypingSaysWhatTheSetStartsFrom() {
    let flow = onWorkingSet(typed: SetValues(weight: 32.5, reps: 8))
    XCTAssertEqual(flow.startChoice?.usesEntered, true)
    XCTAssertFalse(flow.canSetEnteredAside)
  }

  func testLoggedOnThePhoneTheTypingNoLongerCounts() {
    var flow = onWorkingSet(typed: SetValues(weight: 35, reps: 6))
    var view = typing(SetValues(weight: 35, reps: 6))
    view.exercises[0].sets[1].logged = SetValues(weight: 35, reps: 6)
    flow.update(view, now: t0)
    XCTAssertEqual(flow.cursor, ref(press, "working", 1))
    XCTAssertNil(flow.enteredValues(ref(press, "working", 0)))
  }

  func testThePhonesStateCarriesItAndAnOlderOneDoesNot() throws {
    let json = phoneJSON.replacingOccurrences(
      of: "\"last\":{\"weight\":30,\"reps\":9},\"logged\":null,",
      with: "\"last\":{\"weight\":30,\"reps\":9},\"logged\":null,\"entered\":{\"weight\":35},")
    let view = try XCTUnwrap(PhoneState.decode(json)?.workout)
    XCTAssertEqual(view.exercises[0].sets[1].entered, SetValues(weight: 35))
    XCTAssertNil(phoneView().exercises[0].sets[1].entered)
  }
}
