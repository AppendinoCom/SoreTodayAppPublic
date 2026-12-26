import XCTest
@testable import WatchCore

final class CardioFlowTests: XCTestCase {
  let zones = HeartZones(lowers: [133, 146, 159, 172])

  func segments() -> [CardioSegmentPlan] {
    [
      CardioSegmentPlan(ref: ref("run", "warmup", 0), kind: "warmup", seconds: 120, zone: 1),
      CardioSegmentPlan(ref: ref("run", "working", 0), kind: "work", seconds: 180, zone: 4),
      CardioSegmentPlan(ref: ref("run", "working", 1), kind: "cooldown", meters: 1000),
    ]
  }

  func testZonesFollowTheSpecExample() {
    XCTAssertEqual(zones.zone(of: 120), 1)
    XCTAssertEqual(zones.zone(of: 150), 3)
    XCTAssertEqual(zones.zone(of: 200), 5)
    XCTAssertEqual(zones.label(of: 2), "133–145 bpm")
    XCTAssertEqual(zones.label(of: 1), "<133 bpm")
  }

  func testATimedSegmentEndsByItselfAndADistanceOneOnNext() {
    var flow = CardioFlow(segments: segments(), zones: zones, now: t0)
    XCTAssertEqual(flow.update(now: t0 + 60, heartRate: 120), [])
    XCTAssertEqual(flow.update(now: t0 + 120, heartRate: 125), [.segmentStarted(index: 1)])
    XCTAssertEqual(flow.results.first?.seconds, 120)
    XCTAssertEqual(flow.results.first?.zoneSeconds, [60, 0, 0, 0, 0])
    _ = flow.update(now: t0 + 300, meters: 900)
    XCTAssertEqual(flow.current?.kind, "cooldown")
    _ = flow.update(now: t0 + 400, meters: 1500)
    XCTAssertEqual(flow.metersLeft, 400)
    XCTAssertEqual(flow.next(now: t0 + 500), [.finished])
    XCTAssertEqual(flow.results.last?.meters, 600)
  }

  func testATimeGoalSignalsOnceAndGoesOnUntilEnded() {
    let goal = CardioSegmentPlan(
      ref: ref("tm", "working", 0), kind: "steady", seconds: 600, goal: "time")
    var flow = CardioFlow(segments: [goal], zones: zones, now: t0)
    XCTAssertEqual(flow.update(now: t0 + 300), [])
    XCTAssertEqual(flow.timeLeft(at: t0 + 300), 300)
    XCTAssertEqual(flow.update(now: t0 + 600), [.goalReached])
    XCTAssertEqual(flow.update(now: t0 + 700), [])
    XCTAssertFalse(flow.isFinished)
    XCTAssertNil(flow.timeLeft(at: t0 + 700))
    XCTAssertEqual(flow.next(now: t0 + 900), [.finished])
    XCTAssertEqual(flow.results.first?.seconds, 900)
  }

  func testADistanceGoalSignalsWhenCoveredAndAnOpenOneNever() {
    let goal = CardioSegmentPlan(
      ref: ref("run", "working", 0), kind: "steady", meters: 5000, goal: "distance")
    var flow = CardioFlow(segments: [goal], zones: zones, now: t0)
    XCTAssertEqual(flow.update(now: t0 + 60, meters: 4000), [])
    XCTAssertEqual(flow.metersLeft, 1000)
    XCTAssertEqual(flow.update(now: t0 + 90, meters: 5000), [.goalReached])
    XCTAssertNil(flow.metersLeft)
    var open = CardioFlow(
      segments: [CardioSegmentPlan(ref: ref("run", "working", 0), kind: "steady", goal: "none")],
      zones: zones, now: t0)
    XCTAssertEqual(open.update(now: t0 + 7200, meters: 20000), [])
    XCTAssertFalse(open.isFinished)
  }

  func testOutOfZoneAlertsAfterTwentySecondsAtMostOnceAMinute() {
    var flow = CardioFlow(segments: segments(), zones: zones, now: t0)
    _ = flow.update(now: t0 + 120)
    // Work segment, target zone 4; heart rate stays in zone 2.
    XCTAssertEqual(flow.update(now: t0 + 150, heartRate: 140), [], "first minute is quiet")
    XCTAssertEqual(flow.update(now: t0 + 185, heartRate: 140), [])
    XCTAssertEqual(flow.update(now: t0 + 200, heartRate: 140), [], "not yet 20 s")
    XCTAssertEqual(flow.update(now: t0 + 205, heartRate: 140), [.outOfZone(above: false, zone: 4)])
    XCTAssertEqual(flow.update(now: t0 + 230, heartRate: 140), [], "once a minute")
    flow.alertsOn = false
    XCTAssertEqual(flow.update(now: t0 + 270, heartRate: 140), [])
  }

  func testPausedTimeDoesNotCount() {
    var flow = CardioFlow(segments: segments(), zones: zones, now: t0)
    flow.pause(now: t0 + 30)
    XCTAssertEqual(flow.update(now: t0 + 200), [])
    flow.resume(now: t0 + 200)
    XCTAssertEqual(flow.timeLeft(at: t0 + 200), 90)
    XCTAssertEqual(flow.elapsed(at: t0 + 200), 30)
  }

  func testEndClosesEverySegment() {
    var flow = CardioFlow(segments: segments(), zones: nil, now: t0)
    flow.end(now: t0 + 50)
    XCTAssertTrue(flow.isFinished)
    XCTAssertEqual(flow.results.count, 3)
  }
}

final class WorkoutFlowCardioTests: XCTestCase {
  func cardioView() -> WorkoutView {
    var view = phoneView()
    view.exercises[1].cardio = CardioView(modality: "run", activity: "running", location: "outdoor")
    view.exercises[1].sets[0].kind = "time"
    view.exercises[1].sets[0].suggested = SetValues(seconds: 300)
    view.exercises[1].sets[0].segment = SegmentView(kind: "work", zone: 4, pace: [300, 320])
    return view
  }

  func testACardioExerciseBecomesSegmentsAndIsLoggedSetBySet() throws {
    var flow = WorkoutFlow(view: cardioView())
    _ = flow.jump(to: curl, now: t0)
    XCTAssertTrue(flow.isOnCardio)
    let segments = flow.cardioSegments(of: curl)
    XCTAssertEqual(segments.first?.zone, 4)
    XCTAssertEqual(segments.first?.paceFrom, 300)
    let result = SegmentResult(
      ref: segments[0].ref, seconds: 310, meters: 1000, heartRate: 160,
      zoneSeconds: [0, 0, 10, 300, 0])
    let events = flow.logCardio([result], effort: 7, now: t0)
    XCTAssertEqual(events.first?.hr, 160)
    XCTAssertEqual(events.first?.zones, [0, 0, 10, 300, 0])
    XCTAssertEqual(events.first?.effort, 7)
    XCTAssertTrue(flow.isLogged(segments[0].ref))
    XCTAssertNotEqual(flow.cursor?.exerciseKey, curl)
  }
}
