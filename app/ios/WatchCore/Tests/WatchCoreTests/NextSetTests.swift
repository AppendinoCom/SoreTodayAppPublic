import XCTest

@testable import WatchCore

/// W5: during the rest the watch says what the next set is, to load it.
final class NextSetTests: XCTestCase {
  func testAfterAWarmUpTheFirstWorkingSetWithItsTarget() throws {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.done(now: t0)
    let next = try XCTUnwrap(flow.nextSetLine)
    XCTAssertEqual(next.exercise, "Incline DB Press")
    XCTAssertFalse(next.isNewExercise)
    XCTAssertEqual(next.label, "Set 1 of 2")
    XCTAssertEqual(next.target, "32.5 kg × 8")
    XCTAssertNil(next.rir, "the plan sets no RIR on this set")
    XCTAssertFalse(next.isWarmup)
  }

  func testRirOnlyWhereThePlanSetsIt() throws {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.done(now: t0)
    flow.endRest()
    _ = flow.done(now: t0)
    XCTAssertEqual(try XCTUnwrap(flow.nextSetLine).rir, "RIR 2")
  }

  func testNeverRirOnAWarmUp() throws {
    var view = phoneView()
    view.exercises[0].sets[0].rir = 2
    let flow = WorkoutFlow(view: view)
    var line = try XCTUnwrap(flow.line(for: ref(press, "warmup", 0)))
    XCTAssertTrue(line.isWarmup)
    XCTAssertNil(line.rir)
    line = try XCTUnwrap(flow.line(for: ref(press, "working", 1)))
    XCTAssertEqual(line.rir, "RIR 2")
  }

  func testTheNextExerciseIsNamed() throws {
    var flow = WorkoutFlow(view: phoneView())
    for _ in 0..<2 {
      _ = flow.done(now: t0)
      flow.endRest()
    }
    _ = flow.done(now: t0)
    let next = try XCTUnwrap(flow.nextSetLine)
    XCTAssertTrue(next.isNewExercise)
    XCTAssertEqual(next.exercise, "Curl")
    XCTAssertEqual(next.label, "Set 1 of 2")
    XCTAssertEqual(next.target, "12 kg × 10")
  }

  func testLastTimeSwitchedOnShowsLastTime() throws {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.done(now: t0)
    flow.endRest()
    _ = flow.chooseStart(.last, now: t0)
    _ = flow.done(now: t0)
    XCTAssertEqual(try XCTUnwrap(flow.nextSetLine).target, "30 kg × 7")
  }

  func testNothingNextAfterTheLastSet() {
    var flow = WorkoutFlow(view: phoneView())
    for _ in 0..<3 { _ = flow.skipSet(now: t0) }
    flow.startNextExercise()
    XCTAssertEqual(flow.cursor, ref(curl, "working", 0))
    _ = flow.done(now: t0)
    XCTAssertEqual(flow.cursor, ref(curl, "working", 1), "no rest after the first curl")
    _ = flow.done(now: t0)
    guard case .rest = flow.phase else { return XCTFail("the last set rests 90 s") }
    XCTAssertNil(flow.nextSetLine)
  }

  func testAWeightLoggedTodayFillsASetWithoutASuggestion() throws {
    var view = phoneView()
    view.exercises[1].sets[1].suggested = SetValues(reps: 9)
    var flow = WorkoutFlow(view: view)
    for _ in 0..<3 { _ = flow.skipSet(now: t0) }
    flow.startNextExercise()
    _ = flow.done(now: t0)
    // The first curl set rests 0 s: the line is asked for directly.
    XCTAssertEqual(try XCTUnwrap(flow.line(for: ref(curl, "working", 1))).target, "12 kg × 9")
  }
}
