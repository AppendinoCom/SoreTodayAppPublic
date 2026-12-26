import XCTest
@testable import WatchCore

final class PhaseAlertTests: XCTestCase {
  func testRepeatsEveryOneAndAHalfSecondsUntilAcknowledged() {
    var alert = PhaseAlert(index: 3, at: t0)
    XCTAssertFalse(alert.isDue(at: t0 + 1), "the first pattern played at the change")
    XCTAssertTrue(alert.isDue(at: t0 + 1.5))
    XCTAssertFalse(alert.isDue(at: t0 + 2.9))
    XCTAssertTrue(alert.isDue(at: t0 + 3.0))
    alert.acknowledge()
    XCTAssertFalse(alert.isDue(at: t0 + 4.5))
    XCTAssertFalse(alert.isActive(at: t0 + 4.5))
  }

  func testGivesUpAfterTwentySeconds() {
    var alert = PhaseAlert(index: 1, at: t0)
    XCTAssertTrue(alert.isDue(at: t0 + 19.5))
    XCTAssertFalse(alert.isActive(at: t0 + 20))
    XCTAssertFalse(alert.isDue(at: t0 + 21))
  }

  func testALateLookPlaysOnceNotABurst() {
    var alert = PhaseAlert(index: 1, at: t0)
    XCTAssertTrue(alert.isDue(at: t0 + 9))
    XCTAssertFalse(alert.isDue(at: t0 + 9.2))
    XCTAssertEqual(alert.played, 7)
  }

  func intervalSet() -> [CardioSegmentPlan] {
    [
      CardioSegmentPlan(ref: ref("run", "working", 0), kind: "steady", seconds: 1800),
      CardioSegmentPlan(
        ref: ref("run", "working", 1), kind: "work", seconds: 30, round: 1, rounds: 7),
      CardioSegmentPlan(
        ref: ref("run", "working", 2), kind: "recovery", seconds: 30, round: 1, rounds: 7),
      CardioSegmentPlan(
        ref: ref("run", "working", 3), kind: "work", seconds: 30, round: 2, rounds: 7),
    ]
  }

  func testOnlyTheEndOfWorkIsFeltUntilNoticed() {
    let kinds = ["warmup", "work", "recovery", "work", "cooldown"]
    let segments = kinds.enumerated().map { i, kind in
      CardioSegmentPlan(ref: ref("run", "working", i), kind: kind, seconds: 30)
    }
    let flow = CardioFlow(segments: segments, zones: nil, now: t0)
    XCTAssertFalse(flow.endsWork(at: 0), "the start")
    XCTAssertFalse(flow.endsWork(at: 1), "warm-up to work")
    XCTAssertTrue(flow.endsWork(at: 2), "work to rest")
    XCTAssertFalse(flow.endsWork(at: 3), "rest to work")
    XCTAssertTrue(flow.endsWork(at: 4), "the last work to the cool-down")
  }

  func testASteadySessionNeverInsists() {
    let segments = ["warmup", "steady", "cooldown"].enumerated().map { i, kind in
      CardioSegmentPlan(ref: ref("run", "working", i), kind: kind, seconds: 300)
    }
    let flow = CardioFlow(segments: segments, zones: nil, now: t0)
    XCTAssertFalse((0...3).contains(where: flow.endsWork))
  }

  func testTheCardSaysThePhaseItsLengthAndTheRound() {
    let flow = CardioFlow(segments: intervalSet(), zones: nil, now: t0)
    XCTAssertEqual(flow.phaseCard(at: 0).title, "STEADY 30:00")
    XCTAssertNil(flow.phaseCard(at: 0).detail)
    XCTAssertEqual(flow.phaseCard(at: 2).title, "REST 0:30")
    XCTAssertEqual(flow.phaseCard(at: 2).detail, "Round 1 of 7")
    XCTAssertEqual(flow.phaseCard(at: 3).title, "WORK 0:30")
    XCTAssertEqual(flow.phaseCard(at: 3).detail, "Round 2 of 7")
  }

  func testTheClockDoesNotWaitForTheAcknowledgement() {
    var flow = CardioFlow(segments: intervalSet(), zones: nil, now: t0)
    XCTAssertEqual(flow.update(now: t0 + 1800), [.segmentStarted(index: 1)])
    // No acknowledgement: 30 s later the next phase starts anyway.
    XCTAssertEqual(flow.update(now: t0 + 1830), [.segmentStarted(index: 2)])
  }

  func testASegmentDecodesItsRoundAndOldOnesHaveNone() throws {
    let json = #"{"kind":"recovery","zone":1,"round":4,"rounds":7}"#
    let view = try JSONDecoder().decode(SegmentView.self, from: Data(json.utf8))
    XCTAssertEqual(view.round, 4)
    XCTAssertEqual(view.rounds, 7)
    let old = try JSONDecoder().decode(
      SegmentView.self, from: Data(#"{"kind":"work","zone":4}"#.utf8))
    XCTAssertNil(old.round)
  }
}
