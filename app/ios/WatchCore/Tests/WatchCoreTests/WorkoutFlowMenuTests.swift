import XCTest
@testable import WatchCore

final class WorkoutFlowMenuTests: XCTestCase {
  func testASupersetAlternatesItsExercisesAfterTheWarmUps() {
    var view = phoneView()
    view.exercises[0].superset = "A"
    view.exercises[1].superset = "A"
    var flow = WorkoutFlow(view: view)
    XCTAssertEqual(flow.supersetTag, "A1")
    _ = flow.done(now: t0)
    flow.endRest()
    XCTAssertEqual(flow.cursor, ref(press, "working", 0), "the press warm-up first")
    _ = flow.done(now: t0)
    flow.endRest()
    flow.startNextExercise()
    XCTAssertEqual(flow.cursor, ref(curl, "working", 0), "then the partner")
    XCTAssertEqual(flow.supersetTag, "A2")
    _ = flow.done(now: t0)
    flow.endRest()
    flow.startNextExercise()
    XCTAssertEqual(flow.cursor, ref(press, "working", 1), "and back")
  }

  func testSkippingTheExerciseGoesToTheNextAndTellsThePhone() throws {
    var flow = WorkoutFlow(view: phoneView())
    let event = try XCTUnwrap(flow.skipExercise(now: t0))
    XCTAssertEqual(event.kind, "exerciseSkipped")
    XCTAssertEqual(event.exerciseKey, press)
    XCTAssertEqual(flow.phase, .nextExercise(ref(curl, "working", 0)))
  }

  func testCompletingIsOfferedOnlyOnceAWorkingSetIsLoggedAndOneIsOpen() {
    var flow = WorkoutFlow(view: phoneView())
    XCTAssertFalse(flow.canCompleteExercise, "nothing done: that is a skip")
    _ = flow.done(now: t0)
    flow.endRest()
    XCTAssertFalse(flow.canCompleteExercise, "a warm-up is not a working set")
    _ = flow.done(now: t0)
    flow.endRest()
    XCTAssertTrue(flow.canCompleteExercise)
  }

  func testCompletingKeepsTheLoggedSetsAndGoesToTheNextExercise() throws {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.done(now: t0)
    flow.endRest()
    _ = flow.done(now: t0)
    flow.endRest()
    XCTAssertEqual(flow.cursor, ref(press, "working", 1))
    let event = try XCTUnwrap(flow.completeExercise(now: t0))
    XCTAssertEqual(event.kind, "exerciseCompleted")
    XCTAssertEqual(event.exerciseKey, press)
    XCTAssertEqual(flow.phase, .nextExercise(ref(curl, "working", 0)))
    XCTAssertFalse(flow.isLogged(ref(press, "working", 1)), "the open set is not done")
  }

  func testAnExerciseCompletedOnThePhoneMovesTheWatchOn() {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.done(now: t0)
    flow.endRest()
    XCTAssertEqual(flow.cursor, ref(press, "working", 0))
    var newer = phoneView()
    newer.exercises[0].sets[0].logged = SetValues(weight: 15, reps: 8)
    newer.exercises[0].completedFlag = true
    flow.update(newer, now: t0)
    XCTAssertEqual(flow.phase, .nextExercise(ref(curl, "working", 0)))
    XCTAssertEqual(flow.progress(of: newer.exercises[0]).total, 0, "asks for what was done")
  }

  func testACompletedExerciseDecodesAndAnOlderPhoneLeavesItOpen() {
    XCTAssertFalse(phoneView().exercises[0].completed)
    let json = phoneJSON.replacingOccurrences(
      of: "\"name\":\"Curl\",\"skipped\":false",
      with: "\"name\":\"Curl\",\"skipped\":false,\"completed\":true")
    let view = PhoneState.decode(json)!.workout!
    XCTAssertTrue(view.exercises[1].completed)
    XCTAssertTrue(view.exercises[1].isClosed)
  }

  func testWarmUpsDoneLogsThemAndGoesToTheFirstWorkingSet() {
    var flow = WorkoutFlow(view: phoneView())
    let events = flow.warmupsDone(now: t0)
    XCTAssertEqual(events.map(\.kind), ["setLogged"])
    XCTAssertEqual(events.first?.setType, "warmup")
    XCTAssertEqual(flow.cursor, ref(press, "working", 0))
    XCTAssertEqual(flow.phase, .set)
  }

  func testATimedSetLogsTheSecondsItRan() throws {
    var view = phoneView()
    view.exercises[1].sets[0].kind = "time"
    view.exercises[1].sets[0].suggested = SetValues(seconds: 45)
    var flow = WorkoutFlow(view: view)
    _ = flow.jump(to: curl, now: t0)
    flow.startTimer(now: t0)
    XCTAssertEqual(flow.phase, .timing(since: t0))
    let event = try XCTUnwrap(flow.done(now: t0 + 52))
    XCTAssertEqual(event.seconds, 52)
  }

  func testTheLoadWheelOfAChoiceExerciseIsItsList() {
    var view = phoneView()
    view.exercises[1].sets[0].kind = "choice"
    view.exercises[1].sets[0].suggested = SetValues(weightText: "Green", reps: 12)
    view.exercises[1].choiceList = [
      ChoiceView(label: "Yellow"), ChoiceView(label: "Green"), ChoiceView(label: "Blue"),
    ]
    var flow = WorkoutFlow(view: view)
    _ = flow.jump(to: curl, now: t0)
    _ = flow.finish(now: t0)
    XCTAssertEqual(flow.finishWheels?.choices, ["Yellow", "Green", "Blue"])
    XCTAssertNil(flow.finishWheels?.weights, "a load list, not kilograms")
    flow.focusWheel(.weight)
    flow.pickChoice("Blue")
    XCTAssertEqual(flow.shownValues?.weightText, "Blue")
    XCTAssertNil(flow.shownValues?.weight)
  }

  func testEffortOnlyWhereThePlanAsks() {
    var flow = WorkoutFlow(view: phoneView())
    flow.setEffort(1)
    XCTAssertNil(flow.shownValues?.rir, "a warm-up has no RIR")
    _ = flow.jump(to: press, now: t0)
    _ = flow.warmupsDone(now: t0)
    _ = flow.done(now: t0)
    flow.endRest()
    XCTAssertEqual(flow.cursor, ref(press, "working", 1))
    flow.setEffort(1)
    XCTAssertEqual(flow.shownValues?.rir, 1)
  }

  func testASwapFollowsTheSlotToItsNewExercise() throws {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.warmupsDone(now: t0)
    let event = try XCTUnwrap(flow.swap(to: "dips", now: t0))
    XCTAssertEqual(event.kind, "exerciseSwapped")
    XCTAssertEqual(event.exerciseId, "dips")
    var swapped = phoneView()
    swapped.exercises[0].key = "d1.press/dips"
    swapped.exercises[0].sets[0].logged = SetValues(weight: 15, reps: 8)
    flow.update(swapped, now: t0)
    XCTAssertEqual(flow.cursor, ref("d1.press/dips", "working", 0))
  }

  func testTheOverviewCountsWorkingSetsAndJumps() {
    var flow = WorkoutFlow(view: phoneView())
    XCTAssertTrue(flow.progress(of: flow.view.exercises[0]) == (0, 2))
    _ = flow.jump(to: curl, now: t0)
    XCTAssertEqual(flow.cursor, ref(curl, "working", 0))
  }

  func testNewFieldsDecodeAndOldOnesStillDo() throws {
    let json = phoneJSON.replacingOccurrences(
      of: #""crownWeights":[0,10,12,14],"#,
      with: ##""crownWeights":[0,10,12,14],"superset":"A","note":"Slow","choices":[{"label":"Green","color":"#00AA00"}],"substitutes":[{"id":"hammer","name":"Hammer Curl","reason":"Same muscle"}],"##)
    let view = try XCTUnwrap(PhoneState.decode(json)?.workout)
    XCTAssertEqual(view.exercises[1].superset, "A")
    XCTAssertEqual(view.exercises[1].note, "Slow")
    XCTAssertEqual(view.exercises[1].choices.first?.color, "#00AA00")
    XCTAssertEqual(view.exercises[1].substitutes.first?.id, "hammer")
    XCTAssertTrue(view.exercises[0].choices.isEmpty)
  }

  func testTheCrownMovesTheEndOfTheRest() {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.done(now: t0)
    flow.extendRest(by: 15, now: t0)
    XCTAssertEqual(flow.phase, .rest(endsAt: t0 + 45, next: ref(press, "working", 0)))
    flow.extendRest(by: -120, now: t0 + 10)
    XCTAssertEqual(flow.phase, .rest(endsAt: t0 + 10, next: ref(press, "working", 0)))
  }
}
