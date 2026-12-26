import XCTest
@testable import WatchCore

final class PhaseCueTests: XCTestCase {
  func segments() -> [CardioSegmentPlan] {
    [
      CardioSegmentPlan(ref: ref("run", "warmup", 0), kind: "warmup", seconds: 120),
      CardioSegmentPlan(ref: ref("run", "working", 0), kind: "work", seconds: 60),
    ]
  }

  func testCountsDown3To1OnceEachThenChangesPhase() {
    var flow = CardioFlow(segments: segments(), zones: nil, now: t0)
    var cues: [CardioCue] = []
    for second in [110, 117, 117, 118, 119, 120] {
      cues += flow.update(now: t0 + TimeInterval(second))
    }
    XCTAssertEqual(
      cues,
      [
        .segmentEnding(secondsLeft: 3), .segmentEnding(secondsLeft: 2),
        .segmentEnding(secondsLeft: 1), .segmentStarted(index: 1),
      ])
  }

  func testTheLastSegmentHasNoCountdown() {
    var flow = CardioFlow(segments: segments(), zones: nil, now: t0)
    _ = flow.update(now: t0 + 120)
    let cues = (177...179).flatMap { flow.update(now: t0 + TimeInterval($0)) }
    XCTAssertEqual(cues, [])
    XCTAssertEqual(flow.update(now: t0 + 180), [.finished])
  }

  func testAPausedSessionDoesNotCountDown() {
    var flow = CardioFlow(segments: segments(), zones: nil, now: t0)
    flow.pause(now: t0 + 100)
    XCTAssertEqual(flow.update(now: t0 + 118), [])
  }

  func testTheChangeIsThreeStrongTapsAndTheCountdownAClick() {
    XCTAssertEqual(PhaseHaptics.change.map(\.tap), [.notification, .notification, .start])
    XCTAssertTrue(PhaseHaptics.change.dropFirst().allSatisfy { $0.after >= 0.5 })
    XCTAssertEqual(PhaseHaptics.countdown, [HapticStep(.click)])
  }

  func testAFreshStrapComesFirstUnlessTheWatchIsPreferred() {
    let strap = (bpm: 150, name: "Polar H10", at: t0)
    let first = WatchHeart.choose(own: 140, strap: strap, now: t0 + 2, prefersWatch: false)
    XCTAssertEqual(first.bpm, 150)
    XCTAssertEqual(first.source, "Polar H10")
    let watch = WatchHeart.choose(own: 140, strap: strap, now: t0 + 2, prefersWatch: true)
    XCTAssertEqual(watch.bpm, 140)
    XCTAssertEqual(watch.source, "Apple Watch")
  }

  func testTheOtherStandsInWhenThePreferredIsSilent() {
    let strap = (bpm: 150, name: "Polar H10", at: t0)
    let standIn = WatchHeart.choose(own: nil, strap: strap, now: t0 + 2, prefersWatch: true)
    XCTAssertEqual(standIn.bpm, 150)
    let stale = WatchHeart.choose(own: 140, strap: strap, now: t0 + 30, prefersWatch: false)
    XCTAssertEqual(stale.bpm, 140)
    XCTAssertEqual(stale.source, "Apple Watch")
  }

  func testThePhaseFlagsAreRead() throws {
    let json = """
      {"id":"w","name":"W","startedAt":"2026-12-12T18:00:00Z","finished":false,"unit":"kg",
       "perKg":1,"exercises":[],"phaseHaptics":false,"phaseCues":false,"heartPrimary":"watch"}
      """
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    let view = try decoder.decode(WorkoutView.self, from: Data(json.utf8))
    XCTAssertEqual(view.phaseHaptics, false)
    XCTAssertEqual(view.phaseCues, false)
    XCTAssertEqual(view.heartPrimary, "watch")
  }
}
