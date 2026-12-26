import XCTest
@testable import WatchCore

final class WorkoutFlowTests: XCTestCase {
  func testStartsOnThePhonesCurrentSet() {
    let flow = WorkoutFlow(view: phoneView())
    XCTAssertEqual(flow.cursor, ref(press, "warmup", 0))
    XCTAssertEqual(flow.phase, .set)
    XCTAssertEqual(flow.shownValues, SetValues(weight: 15, reps: 8))
  }

  func testDoneLogsTheValuesShownAndRests() throws {
    var flow = WorkoutFlow(view: phoneView())
    let event = try XCTUnwrap(flow.done(now: t0))
    XCTAssertEqual(event.kind, "setLogged")
    XCTAssertEqual(event.weight, 15)
    XCTAssertEqual(flow.phase, .rest(endsAt: t0 + 30, next: ref(press, "working", 0)))
    flow.endRest()
    XCTAssertEqual(flow.cursor, ref(press, "working", 0))
    XCTAssertEqual(flow.shownValues, SetValues(weight: 32.5, reps: 8))
  }

  func testTheLastSetOfAnExerciseLeadsToTheNextExercise() {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.skipSet(now: t0)
    _ = flow.done(now: t0)
    flow.endRest()
    _ = flow.done(now: t0)
    flow.endRest()
    XCTAssertEqual(flow.phase, .nextExercise(ref(curl, "working", 0)))
    flow.startNextExercise()
    XCTAssertEqual(flow.currentExercise?.name, "Curl")
    // No rest after the first curl set: straight to the second.
    _ = flow.done(now: t0)
    XCTAssertEqual(flow.phase, .set)
    XCTAssertEqual(flow.cursor, ref(curl, "working", 1))
    _ = flow.done(now: t0)
    flow.endRest()
    XCTAssertEqual(flow.phase, .summary)
  }

  func testASetLoggedOnThePhoneMovesTheWatchOn() {
    var flow = WorkoutFlow(view: phoneView())
    var newer = phoneView()
    newer.exercises[0].sets[0].logged = SetValues(weight: 15, reps: 8)
    flow.update(newer, now: t0)
    XCTAssertEqual(flow.cursor, ref(press, "working", 0))
    XCTAssertEqual(flow.phase, .set)
  }

  func testAPhoneViewWithTheWatchsSetDropsTheLocalCopy() {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.done(now: t0)
    XCTAssertEqual(flow.localLogs.count, 1)
    var newer = phoneView()
    newer.exercises[0].sets[0].logged = SetValues(weight: 15, reps: 8)
    flow.update(newer, now: t0)
    XCTAssertTrue(flow.localLogs.isEmpty)
    XCTAssertTrue(flow.isLogged(ref(press, "warmup", 0)))
  }

  func testASetWithoutASuggestionStartsFromTodaysWeight() {
    var view = phoneView()
    view.exercises[1].sets[1].suggested = SetValues(reps: 9)
    var flow = WorkoutFlow(view: view)
    for _ in 0..<3 { _ = flow.skipSet(now: t0) }
    flow.startNextExercise()
    XCTAssertNil(flow.finish(now: t0), "opens the wheels")
    flow.focusWheel(.weight)
    flow.pickWeight(14)
    _ = flow.done(now: t0)
    XCTAssertEqual(flow.cursor, ref(curl, "working", 1))
    XCTAssertEqual(flow.shownValues, SetValues(weight: 14, reps: 9))
  }

  func testSummaryCountsWorkingSetsAndVolume() {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.done(now: t0)
    flow.endRest()
    _ = flow.done(now: t0)
    let summary = FlowSummary(flow, now: flow.view.startedAt + 1800)
    XCTAssertEqual(summary.sets, 1, "warm-ups do not count")
    XCTAssertEqual(summary.volumeKg, 260)
    XCTAssertEqual(summary.duration, 1800)
  }
}

final class DisplayTests: XCTestCase {
  /// Reported: the rest reads `1:05`, not `1 min`, wrist down.
  func testTheRestShowsSecondsWithTheWristDown() {
    XCTAssertEqual(Display.restClock(65, dimmed: true), "1:05")
    XCTAssertEqual(Display.restClock(42, dimmed: true), "0:42")
    XCTAssertEqual(Display.restClock(65, dimmed: false), "1:05")
  }

  func testTheRestIntervalNeverRunsBackwards() {
    let ends = t0.addingTimeInterval(90)
    XCTAssertEqual(Display.restInterval(now: t0, endsAt: ends), t0...ends)
    let late = ends.addingTimeInterval(5)
    XCTAssertEqual(Display.restInterval(now: late, endsAt: ends), ends...ends)
  }

  func testTargets() {
    XCTAssertEqual(Display.target(SetValues(weight: 32.5, reps: 8), unit: "kg", perKg: 1), "32.5 kg × 8")
    XCTAssertEqual(Display.target(SetValues(reps: 12), unit: "kg", perKg: 1), "BW × 12")
    XCTAssertEqual(Display.target(SetValues(weightText: "Green", reps: 12), unit: "kg", perKg: 1), "Green × 12")
    XCTAssertEqual(Display.target(SetValues(weight: 30, reps: 5), unit: "lb", perKg: 2.20462), "66.1 lb × 5")
    XCTAssertEqual(Display.short(SetValues(weight: 30, reps: 9), perKg: 1), "30 × 9")
  }

  func testLabels() {
    let view = phoneView()
    XCTAssertEqual(Display.setLabel(view.exercises[0].sets[0], in: view.exercises[0]), "Warm-up 1 of 1")
    XCTAssertEqual(Display.setLabel(view.exercises[0].sets[2], in: view.exercises[0]), "Set 2 of 2")
    XCTAssertEqual(Display.repRange(view.exercises[0].sets[1]), "6–8")
    XCTAssertNil(Display.repRange(view.exercises[0].sets[0]))
    XCTAssertEqual(Display.clock(65), "1:05")
    XCTAssertEqual(Display.todayLine(TodayView(name: "Push A", exerciseCount: 6, week: 3)), "Week 3 · 6 exercises")
  }
}
