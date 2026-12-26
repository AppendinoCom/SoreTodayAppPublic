import XCTest
@testable import WatchCore

/// The workout screen's "iPhone not connected" hint, and the events of
/// the end of a workout on the watch.
final class PhoneContactTests: XCTestCase {
  func testOutOfReachIsNotConnected() {
    var contact = PhoneContact()
    XCTAssertFalse(contact.isConnected)
    contact.reach(true)
    XCTAssertTrue(contact.isConnected)
    contact.reach(false)
    XCTAssertFalse(contact.isConnected)
  }

  // The bug: the phone app force-quit, the iPhone still in reach, and the
  // watch gave no hint.
  func testInReachButTheAppDoesNotAnswerIsNotConnected() {
    var contact = PhoneContact()
    contact.reach(true)
    contact.unanswered(at: t0)
    XCTAssertFalse(contact.isConnected)
    XCTAssertEqual(contact.unansweredSince, t0)
    contact.unanswered(at: t0.addingTimeInterval(30))
    XCTAssertEqual(contact.unansweredSince, t0, "since the first question")
    // The app is back: any word from it clears the hint.
    contact.heard(at: t0.addingTimeInterval(60))
    XCTAssertTrue(contact.isConnected)
  }

  func testAsksEveryHalfMinuteWhileInReachOnly() {
    var contact = PhoneContact()
    XCTAssertFalse(contact.shouldAsk(now: t0, lastAsked: nil), "not in reach")
    contact.reach(true)
    XCTAssertTrue(contact.shouldAsk(now: t0, lastAsked: nil))
    XCTAssertFalse(contact.shouldAsk(now: t0.addingTimeInterval(10), lastAsked: t0))
    XCTAssertTrue(contact.shouldAsk(now: t0.addingTimeInterval(30), lastAsked: t0))
  }

  func testDiscardAndFinishTravelAsEvents() {
    let discarded = WatchEvent.workoutDiscarded("w1", at: t0)
    XCTAssertEqual(discarded.kind, "workoutDiscarded")
    XCTAssertEqual(discarded.workoutId, "w1")
    XCTAssertTrue(discarded.json().contains("\"kind\":\"workoutDiscarded\""))
    let finished = WatchEvent.workoutFinished("w1", healthSaved: true, at: t0)
    XCTAssertNotEqual(finished.id, discarded.id, "each event its own id")
  }

  func testEventsOfTheEndGoOverConnectivityAlwaysToo() {
    // Finish and Discard ride the same queue as sets: the mirror first when
    // it is up, and WatchConnectivity always (queued with the phone away).
    XCTAssertEqual(EventDelivery.channels(mirrorUp: true), [.mirror, .connectivity])
    XCTAssertEqual(EventDelivery.channels(mirrorUp: false), [.connectivity])
  }
}
