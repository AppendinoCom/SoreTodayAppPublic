import XCTest

@testable import WatchCore

/// The workout's pages (docs/watch/protocol.md, "Pages"): when the watch
/// goes back to the main page, and what the detail and stats pages show.
final class PagesTests: XCTestCase {
  private func returns(_ before: WorkoutFlow, _ after: WorkoutFlow) -> Bool {
    MainMoment.returnsToMain(from: MainMoment(before), to: MainMoment(after))
  }

  func testTheMainPageIsTheMiddleOne() {
    XCTAssertEqual(WorkoutPage.allCases, [.detail, .main, .stats, .media])
  }

  // MARK: Back to the main page

  func testANewSetGoesBackToMain() {
    let before = WorkoutFlow(view: phoneView())
    var after = before
    _ = after.skipSet(now: t0)
    XCTAssertTrue(returns(before, after))
  }

  func testARestStartingAndEndingGoBackToMain() {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.skipSet(now: t0)
    let onSet = flow
    _ = flow.finish(now: t0)
    _ = flow.done(now: t0)
    XCTAssertTrue(flow.phase.isRest)
    XCTAssertTrue(returns(onSet, flow), "rest starts")
    let resting = flow
    flow.endRest()
    XCTAssertTrue(returns(resting, flow), "rest ends")
  }

  func testMovingTheFocusToAnotherExerciseGoesBackToMain() {
    let before = WorkoutFlow(view: phoneView())
    var after = before
    _ = after.jump(to: curl, now: t0)
    XCTAssertTrue(returns(before, after))
  }

  func testWorkOnTheSameSetStaysOnThePage() {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.skipSet(now: t0)
    let before = flow
    _ = flow.chooseStart(.last, now: t0)
    XCTAssertFalse(returns(before, flow), "a pick of Last time")
    _ = flow.finish(now: t0)
    XCTAssertFalse(returns(before, flow), "the finish step is the set's own")
    let finishing = flow
    flow.pickReps(10)
    flow.focusWheel(.weight)
    XCTAssertFalse(returns(finishing, flow), "wheels turned")
  }

  func testMovingARestBy15SecondsStaysOnThePage() {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.skipSet(now: t0)
    _ = flow.finish(now: t0)
    _ = flow.done(now: t0)
    let before = flow
    _ = flow.extendRest(by: 15, now: t0)
    XCTAssertFalse(returns(before, flow))
  }

  func testTheSamePhoneStateAgainStaysOnThePage() {
    var flow = WorkoutFlow(view: phoneView())
    let before = flow
    flow.update(phoneView(), now: t0)
    XCTAssertFalse(returns(before, flow))
  }

  func testCardioGoesBackToMainOnANewSegmentOrAPauseOnly() {
    let plan = [
      CardioSegmentPlan(ref: ref("run", "warmup", 0), kind: "warmup", seconds: 120, zone: 1),
      CardioSegmentPlan(ref: ref("run", "working", 0), kind: "work", seconds: 180, zone: 4),
    ]
    var flow = CardioFlow(
      segments: plan, zones: HeartZones(lowers: [133, 146, 159, 172]), now: t0)
    func moment() -> MainMoment { MainMoment(cardio: flow) }
    let start = moment()
    _ = flow.update(now: t0 + 30, heartRate: 140)
    XCTAssertFalse(MainMoment.returnsToMain(from: start, to: moment()), "a heartbeat")
    _ = flow.update(now: t0 + 120, heartRate: 140)
    let second = moment()
    XCTAssertTrue(MainMoment.returnsToMain(from: start, to: second), "next segment")
    flow.pause(now: t0 + 130)
    XCTAssertTrue(MainMoment.returnsToMain(from: second, to: moment()), "paused")
  }

  // MARK: Stats

  func testStatsFromThePhoneCountWhatTheWatchLoggedSince() throws {
    var view = phoneView()
    view.stats = StatsView(volumeKg: 1000, setsDone: 3, setsTotal: 10)
    var flow = WorkoutFlow(view: view)
    _ = flow.skipSet(now: t0)
    _ = flow.finish(now: t0)
    flow.pickReps(8)
    flow.pickWeight(32.5)
    _ = flow.done(now: t0)
    let line = flow.statsLine
    XCTAssertEqual(line.volumeKg, 1000 + 32.5 * 8)
    XCTAssertEqual(line.sets?.done, 4)
    XCTAssertEqual(line.sets?.total, 10)
  }

  func testWithoutThePhonesStatsTheWatchCountsItsOwn() {
    var flow = WorkoutFlow(view: phoneView())
    XCTAssertNil(flow.statsLine.volumeKg, "no weight yet: no volume shown")
    XCTAssertEqual(flow.statsLine.sets?.done, 0)
    XCTAssertEqual(flow.statsLine.sets?.total, 4, "working sets only")
    _ = flow.skipSet(now: t0)
    _ = flow.finish(now: t0)
    _ = flow.done(now: t0)
    XCTAssertEqual(flow.statsLine.sets?.done, 1)
    XCTAssertEqual(flow.statsLine.volumeKg, 32.5 * 8)
  }

  func testTheStatsDecodeAndAnOlderPhoneSendsNone() throws {
    XCTAssertNil(phoneView().stats)
    let json = phoneJSON.replacingOccurrences(
      of: "\"unit\":\"kg\",",
      with: "\"unit\":\"kg\",\"stats\":{\"volumeKg\":540,\"setsDone\":2,\"setsTotal\":12},")
    let view = try XCTUnwrap(PhoneState.decode(json)?.workout)
    XCTAssertEqual(view.stats, StatsView(volumeKg: 540, setsDone: 2, setsTotal: 12))
  }

  // MARK: Detail

  func testThePlanLineShowsRIROnlyWhereThePlanSetsIt() {
    XCTAssertEqual(Display.planLine(PlanView(sets: 3, repsMin: 8, repsMax: 10, rir: 2)), "3 × 8–10 · RIR 2")
    XCTAssertEqual(Display.planLine(PlanView(sets: 4, repsMin: 6, repsMax: 6)), "4 × 6")
    XCTAssertEqual(Display.planLine(PlanView(sets: 3, seconds: 45)), "3 × 0:45")
    XCTAssertEqual(Display.planLine(PlanView(sets: 2)), "2 sets")
    XCTAssertEqual(Display.planLine(PlanView(sets: 2, rir: 0, rirMax: 1)), "2 sets · RIR 0–1")
    XCTAssertEqual(Display.planLine(PlanView(sets: 1, repsText: "AMRAP")), "1 × AMRAP")
    XCTAssertNil(Display.planLine(nil))
  }

  func testTheDetailListsTheSetsWithWhereTheyStand() {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.skipSet(now: t0)
    _ = flow.finish(now: t0)
    _ = flow.done(now: t0)
    XCTAssertEqual(flow.detailRows.map(\.state), [.passed, .done, .current], "the rest's next")
    flow.endRest()
    let rows = flow.detailRows
    XCTAssertEqual(rows.map(\.state), [.passed, .done, .current])
    XCTAssertEqual(rows.map(\.isWarmup), [true, false, false])
    XCTAssertEqual(rows[1].values, SetValues(weight: 32.5, reps: 8))
    XCTAssertEqual(rows[2].last, SetValues(weight: 30, reps: 7))
  }

  func testTheOwnNoteAndPlanDecode() throws {
    let json = phoneJSON.replacingOccurrences(
      of: "\"name\":\"Curl\",",
      with: "\"name\":\"Curl\",\"ownNote\":\"Pinky up\",\"plan\":{\"sets\":2,\"repsMin\":8,\"repsMax\":12},")
    let view = try XCTUnwrap(PhoneState.decode(json)?.workout)
    XCTAssertEqual(view.exercises[1].ownNote, "Pinky up")
    XCTAssertEqual(Display.planLine(view.exercises[1].plan), "2 × 8–12")
    XCTAssertNil(view.exercises[0].plan, "an older phone sends none")
  }
}
