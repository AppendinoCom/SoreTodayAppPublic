import XCTest

@testable import WatchCore

/// "A workout gone quiet" (docs/watch/protocol.md): the watch asks, never
/// ends a workout by itself.
final class QuietWorkoutTests: XCTestCase {
  private let quiet = QuietWorkout.quiet

  func testAsksAfterAQuarterHourWithNoWordAndNothingDone() {
    let check = QuietWorkout(lastSign: t0)
    let holding = QuietWorkout.Holding.phoneWorkout(busy: false)
    XCTAssertFalse(check.shouldAsk(holding, now: t0.addingTimeInterval(quiet - 1)))
    XCTAssertTrue(check.shouldAsk(holding, now: t0.addingTimeInterval(quiet)))
  }

  func testASetOrAStateFromThePhonePutsItOff() {
    var check = QuietWorkout(lastSign: t0)
    check.sign(at: t0.addingTimeInterval(600))
    let holding = QuietWorkout.Holding.phoneWorkout(busy: false)
    XCTAssertFalse(check.shouldAsk(holding, now: t0.addingTimeInterval(quiet + 60)))
    check.sign(at: t0)  // an older sign does not go back
    XCTAssertEqual(check.lastSign, t0.addingTimeInterval(600))
  }

  func testKeepGoingWaitsAnotherQuarterHour() {
    var check = QuietWorkout(lastSign: t0)
    let asked = t0.addingTimeInterval(quiet)
    check.keepGoing(now: asked)
    let holding = QuietWorkout.Holding.phoneWorkout(busy: false)
    XCTAssertFalse(check.shouldAsk(holding, now: asked.addingTimeInterval(quiet - 1)))
    XCTAssertTrue(check.shouldAsk(holding, now: asked.addingTimeInterval(quiet)))
  }

  func testNeverAsksDuringAWorkoutStartedWithoutThePhone() {
    let check = QuietWorkout(lastSign: t0)
    XCTAssertFalse(check.shouldAsk(.aloneWorkout, now: t0.addingTimeInterval(3 * quiet)))
  }

  func testNeverAsksDuringARestATimedSetOrCardio() {
    let check = QuietWorkout(lastSign: t0)
    XCTAssertFalse(check.shouldAsk(.phoneWorkout(busy: true), now: t0.addingTimeInterval(2 * quiet)))
    XCTAssertFalse(check.shouldAsk(.nothing, now: t0.addingTimeInterval(2 * quiet)))
  }

  func testARecoveredSessionWithNoWorkoutAsksSoon() {
    let check = QuietWorkout(lastSign: t0)
    XCTAssertFalse(check.shouldAsk(.orphanSession, now: t0.addingTimeInterval(5)))
    XCTAssertTrue(check.shouldAsk(.orphanSession, now: t0.addingTimeInterval(QuietWorkout.orphanGrace)))
  }

  func testARestIsBusy() {
    var flow = WorkoutFlow(view: phoneView())
    XCTAssertFalse(flow.isBusy)
    _ = flow.done(now: t0)
    XCTAssertTrue(flow.isBusy)
  }
}
