import XCTest
@testable import WatchCore

final class ProtocolTests: XCTestCase {
  func testDecodesThePhoneState() throws {
    let view = try XCTUnwrap(PhoneState.decode(phoneJSON)?.workout)
    XCTAssertEqual(view.name, "Push A")
    XCTAssertEqual(view.exercises.count, 2)
    XCTAssertEqual(view.exercises[0].sets[2].rir, 2)
    XCTAssertNil(view.exercises[0].sets[0].rir)
    XCTAssertEqual(view.current, ref(press, "warmup", 0))
    XCTAssertEqual(WireDates.format(view.startedAt), "2026-12-09T17:00:00.000Z")
  }

  func testTheClockLeavesPausesOutAndStandsWhilePaused() throws {
    let plain = try XCTUnwrap(PhoneState.decode(phoneJSON)?.workout)
    let start = plain.startedAt
    XCTAssertFalse(plain.isPaused)
    XCTAssertEqual(plain.elapsedSeconds(at: start.addingTimeInterval(600)), 600)

    let paused = try XCTUnwrap(
      PhoneState.decode(
        phoneJSON.replacingOccurrences(
          of: #""finished":false,"#,
          with: #""finished":false,"pausedSeconds":120,"pausedAt":"2026-12-09T17:30:00.000Z","#))?
        .workout)
    XCTAssertTrue(paused.isPaused)
    // 30 minutes in, 2 of them paused before; the clock stops at 17:30.
    XCTAssertEqual(paused.elapsedSeconds(at: start.addingTimeInterval(1800)), 1680)
    XCTAssertEqual(paused.elapsedSeconds(at: start.addingTimeInterval(3600)), 1680)

    var resumed = paused
    resumed.pausedAt = nil
    XCTAssertFalse(resumed.isPaused)
    XCTAssertEqual(resumed.elapsedSeconds(at: start.addingTimeInterval(3600)), 3480)
  }

  func testDropsAnotherVersionAndBadJSON() {
    XCTAssertNil(PhoneState.decode(#"{"v":2,"workout":null}"#))
    XCTAssertNil(PhoneState.decode("not json"))
    XCTAssertNotNil(PhoneState.decode(#"{"v":1,"workout":null,"today":null}"#))
  }

  func testDecodesDatesWithoutFractions() {
    XCTAssertNotNil(WireDates.parse("2026-12-09T17:00:00Z"))
  }

  func testEncodesALoggedSetAsThePhoneReadsIt() throws {
    let event = WatchEvent.setLogged(
      "w1", ref(press, "working", 1), SetValues(weight: 32.5, reps: 8), at: t0)
    let json = try XCTUnwrap(
      JSONSerialization.jsonObject(with: Data(event.json().utf8)) as? [String: Any])
    XCTAssertEqual(json["v"] as? Int, 1)
    XCTAssertEqual(json["kind"] as? String, "setLogged")
    XCTAssertEqual(json["exerciseKey"] as? String, press)
    XCTAssertEqual(json["setType"] as? String, "working")
    XCTAssertEqual(json["index"] as? Int, 1)
    XCTAssertEqual(json["weight"] as? Double, 32.5)
    XCTAssertEqual(json["reps"] as? Int, 8)
    XCTAssertNil(json["rir"], "nothing is sent that was not logged")
    XCTAssertEqual(json["at"] as? String, WireDates.format(t0))
  }
}

final class EventDeliveryTests: XCTestCase {
  /// Reported: sets done on the watch with the mirror up went over
  /// the mirror alone and never reached a phone app that was not holding
  /// the mirrored session.
  func testEveryEventAlsoGoesOverConnectivity() {
    XCTAssertEqual(EventDelivery.channels(mirrorUp: true), [.mirror, .connectivity])
    XCTAssertEqual(EventDelivery.channels(mirrorUp: false), [.connectivity])
  }
}
