import XCTest

@testable import WatchCore

/// One session clock for the phone and the watch (protocol `clock`).
final class CardioClockTests: XCTestCase {
  let zones = HeartZones(lowers: [133, 146, 159, 172])

  /// A treadmill run as the phone sends it, with its clock when given.
  func treadmillJSON(clock: String?) -> String {
    let clockField = clock.map { ",\"clock\":\($0)" } ?? ""
    return """
      {"v":1,"type":"state","sentAt":"2026-12-09T17:00:00.000Z","today":null,
       "workout":{"id":"w1","name":"Run","startedAt":"2026-12-09T17:00:00.000Z",
        "finished":false,"unit":"kg","perKg":1.0,"zones":[133,146,159,172],
        "current":{"exerciseKey":"tm","setType":"working","index":0},
        "exercises":[
         {"key":"tm","name":"Treadmill","skipped":false,"crownWeights":[],
          "cardio":{"modality":"treadmill","activity":"running","location":"indoor"\(clockField)},
          "sets":[
           {"type":"working","index":0,"kind":"distance","suggested":{"seconds":1800},
            "last":null,"logged":null,"segment":{"kind":"steady","goal":"time"}}]}]}}
      """
  }

  func flow(clock: String?) -> WorkoutFlow {
    WorkoutFlow(view: PhoneState.decode(treadmillJSON(clock: clock))!.workout!)
  }

  func goal() -> [CardioSegmentPlan] {
    [CardioSegmentPlan(ref: ref("tm", "working", 0), kind: "steady", seconds: 1800, goal: "time")]
  }

  func intervals() -> [CardioSegmentPlan] {
    [
      CardioSegmentPlan(ref: ref("run", "warmup", 0), kind: "warmup", seconds: 300),
      CardioSegmentPlan(ref: ref("run", "working", 0), kind: "work", seconds: 60),
      CardioSegmentPlan(ref: ref("run", "working", 1), kind: "recovery", seconds: 120),
    ]
  }

  // MARK: Decoding and the start (bug 1)

  func testTheClockArrivesWithTheCardioExercise() {
    let flow = flow(
      clock: #"{"startedAt":"2026-12-09T17:01:00.000Z","paused":0,"index":0,"segments":1,"segmentStart":0,"changedAt":"2026-12-09T17:01:00.000Z"}"#
    )
    XCTAssertEqual(flow.cardioClock?.segments, 1)
    XCTAssertEqual(flow.cardioClock?.startedAt, WireDates.parse("2026-12-09T17:01:00.000Z"))
  }

  func testStartOnThePhoneStartsTheWatchWithoutATap() {
    // The bug: the watch showed its own Start after the phone started.
    let started = flow(
      clock: #"{"startedAt":"2026-12-09T17:01:00.000Z","paused":0,"index":0,"segments":1,"segmentStart":0}"#
    )
    guard case .start = started.cardioSync(running: nil, settling: false) else {
      return XCTFail("expected the watch to start its session")
    }
    XCTAssertEqual(flow(clock: nil).cardioSync(running: nil, settling: false), .none)
  }

  func testAnEndedOrSettlingSessionIsNotStartedAgain() {
    let ended = flow(
      clock: #"{"startedAt":"2026-12-09T17:01:00.000Z","paused":0,"index":1,"segments":1,"segmentStart":600}"#
    )
    XCTAssertEqual(ended.cardioSync(running: nil, settling: false), .none)
    let running = flow(
      clock: #"{"startedAt":"2026-12-09T17:01:00.000Z","paused":0,"index":0,"segments":1,"segmentStart":0}"#
    )
    XCTAssertEqual(running.cardioSync(running: nil, settling: true), .none)
    guard case .adopt = running.cardioSync(running: "tm", settling: false) else {
      return XCTFail("a running session follows the clock")
    }
  }

  // MARK: One time (bug 2)

  func testTheWatchShowsThePhonesElapsedTime() {
    // The bug: each device counted from its own tap.
    let clock = CardioClock(startedAt: t0, paused: 0, segments: 1, changedAt: t0)
    let cardio = CardioFlow(segments: goal(), zones: zones, joining: clock, now: t0 + 5)
    XCTAssertEqual(cardio.elapsed(at: t0 + 65), 65)
    XCTAssertEqual(cardio.timeLeft(at: t0 + 65), 1800 - 65)
  }

  func testAPauseOnThePhonePausesTheWatchAtThePhonesTime() {
    var cardio = CardioFlow(segments: goal(), zones: zones, now: t0)
    let paused = CardioClock(
      startedAt: t0, pausedAt: t0 + 100, paused: 0, segments: 1, changedAt: t0 + 100)
    XCTAssertEqual(cardio.adopt(paused, now: t0 + 102), [.pauseChanged(paused: true)])
    XCTAssertTrue(cardio.isPaused)
    XCTAssertEqual(cardio.elapsed(at: t0 + 160), 100)
    let resumed = CardioClock(startedAt: t0, paused: 60, segments: 1, changedAt: t0 + 160)
    XCTAssertEqual(cardio.adopt(resumed, now: t0 + 161), [.pauseChanged(paused: false)])
    XCTAssertEqual(cardio.elapsed(at: t0 + 200), 140)
  }

  func testAClockOlderThanTheWatchsOwnChangeIsLeftAlone() {
    var cardio = CardioFlow(segments: goal(), zones: zones, now: t0)
    cardio.pause(now: t0 + 100)
    // The phone had not heard of the pause yet.
    let stale = CardioClock(startedAt: t0, paused: 0, segments: 1, changedAt: t0)
    XCTAssertEqual(cardio.adopt(stale, now: t0 + 101), [])
    XCTAssertTrue(cardio.isPaused)
  }

  func testAWatchRelaunchedMidSessionComesBackOnTheSameTime() {
    let clock = CardioClock(startedAt: t0, paused: 30, segments: 1, changedAt: t0 + 200)
    let cardio = CardioFlow(segments: goal(), zones: zones, joining: clock, now: t0 + 600)
    XCTAssertEqual(cardio.elapsed(at: t0 + 600), 570)
    XCTAssertEqual(cardio.segmentElapsed(at: t0 + 600), 570)
  }

  func testASegmentThePhoneMovedOnToIsMovedOnToHere() {
    var cardio = CardioFlow(segments: intervals(), zones: zones, now: t0)
    let clock = CardioClock(
      startedAt: t0, paused: 0, index: 1, segments: 3, segmentStart: 200, changedAt: t0 + 200)
    XCTAssertEqual(cardio.adopt(clock, now: t0 + 201), [.segmentStarted(index: 1)])
    XCTAssertEqual(cardio.index, 1)
    XCTAssertEqual(cardio.segmentElapsed(at: t0 + 230), 30)
    // Never back: an older index leaves the watch where it is.
    let behind = CardioClock(startedAt: t0, paused: 0, index: 0, segments: 3, changedAt: t0 + 200)
    _ = cardio.adopt(behind, now: t0 + 231)
    XCTAssertEqual(cardio.index, 1)
  }

  func testASegmentStartedOverOnThePhoneStartsOverHere() {
    var cardio = CardioFlow(segments: intervals(), zones: zones, now: t0)
    func clock(start: Int, at: Double) -> CardioClock {
      CardioClock(
        startedAt: t0, paused: 0, index: 0, segments: 3, segmentStart: start, changedAt: t0 + at)
    }
    _ = cardio.adopt(clock(start: 0, at: 0), now: t0)
    _ = cardio.update(now: t0, heartRate: 150, meters: 0)
    _ = cardio.update(now: t0 + 60, heartRate: 150, meters: 200)
    let whole = cardio.timeLeft(at: t0)

    XCTAssertEqual(cardio.adopt(clock(start: 60, at: 60), now: t0 + 60), [])
    XCTAssertEqual(cardio.index, 0)
    XCTAssertEqual(cardio.timeLeft(at: t0 + 60), whole)
    XCTAssertEqual(cardio.elapsed(at: t0 + 60), 60, "the session's time runs on")
    _ = cardio.update(now: t0 + 70, heartRate: 100, meters: 230)

    var over = cardio
    _ = over.next(now: t0 + 80)
    XCTAssertEqual(over.results[0].seconds, 20)
    XCTAssertEqual(over.results[0].meters, 30)
    XCTAssertEqual(over.results[0].zoneSeconds.reduce(0, +), 20)

    // Undo on the phone: the minute before counts again.
    _ = cardio.adopt(clock(start: 0, at: 75), now: t0 + 75)
    _ = cardio.next(now: t0 + 80)
    XCTAssertEqual(cardio.results[0].seconds, 80)
    XCTAssertEqual(cardio.results[0].meters, 230)
    XCTAssertEqual(cardio.results[0].zoneSeconds.reduce(0, +), 80)
  }

  func testTheWatchCountsSegmentsAfterTheOnesDoneBeforeItJoined() {
    // The phone ran the warm-up alone; the watch has the last two.
    var cardio = CardioFlow(segments: Array(intervals().dropFirst()), zones: zones, now: t0)
    let clock = CardioClock(
      startedAt: t0 - 300, paused: 0, index: 1, segments: 3, segmentStart: 300, changedAt: t0)
    XCTAssertEqual(cardio.adopt(clock, now: t0), [])
    XCTAssertEqual(cardio.index, 0)
    XCTAssertEqual(cardio.phoneIndex, 1)
  }

  // MARK: Finish (bug 3)

  func testFinishOnThePhoneEndsTheWatchSession() {
    // The bug: the watch ran on after Finish on the iPhone.
    var cardio = CardioFlow(segments: goal(), zones: zones, now: t0)
    _ = cardio.update(now: t0 + 60, heartRate: 140)
    _ = cardio.update(now: t0 + 90, heartRate: 140)
    let ended = CardioClock(
      startedAt: t0, paused: 0, index: 1, segments: 1, segmentStart: 900, changedAt: t0 + 900)
    XCTAssertEqual(cardio.adopt(ended, now: t0 + 901), [.finished])
    XCTAssertTrue(cardio.isFinished)
    XCTAssertEqual(cardio.results.count, 1)
    XCTAssertEqual(cardio.results.first?.heartRate, 140)
  }

  func testEndWhilePausedEndsWhereItWasPaused() {
    var cardio = CardioFlow(segments: goal(), zones: zones, now: t0)
    cardio.pause(now: t0 + 100)
    cardio.end(now: t0 + 500)
    XCTAssertEqual(cardio.results.first?.seconds, 100)
    XCTAssertFalse(cardio.isPaused)
  }

  func testTheControlEventCarriesTheActionAndThePhonesSegment() {
    let event = WatchEvent.cardioControl("w1", key: "tm", action: "pause", segment: 0, at: t0)
    XCTAssertTrue(event.json().contains(#""action":"pause""#))
    XCTAssertTrue(event.json().contains(#""kind":"cardioControl""#))
    XCTAssertTrue(event.json().contains(#""segment":0"#))
  }

  // MARK: Zones

  func testTimeInTheCurrentZoneAndThePositionInIt() {
    var cardio = CardioFlow(segments: goal(), zones: zones, now: t0)
    _ = cardio.update(now: t0, heartRate: 140)
    _ = cardio.update(now: t0 + 90, heartRate: 141)
    XCTAssertEqual(cardio.currentZone, 2)
    XCTAssertEqual(cardio.secondsInCurrentZone, 90)
    XCTAssertEqual(zones.position(of: 133), 0)
    XCTAssertEqual(zones.position(of: 139), 6.0 / 13.0, accuracy: 1e-9)
    XCTAssertEqual(zones.position(of: 120), 0.0, accuracy: 1e-9)
    XCTAssertEqual(zones.position(of: 250), 1)
  }
}
