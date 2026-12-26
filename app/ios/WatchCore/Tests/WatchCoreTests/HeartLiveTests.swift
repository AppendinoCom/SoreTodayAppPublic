import XCTest
@testable import WatchCore

/// The watch's own heart rate for the phone during any workout part.
final class HeartLiveTests: XCTestCase {
  func testEncodesTheWatchOwnReading() {
    let at = Date(timeIntervalSince1970: 1_800_000_000)
    let json = HeartLive(workoutId: "w1", hr: 128, now: at).json()
    XCTAssertEqual(json, #"{"at":"\#(WireDates.format(at))","hr":128,"workoutId":"w1"}"#)
  }

  func testSendsAtMostOneReadingEveryTwoSeconds() {
    var feed = HeartFeed()
    let start = Date(timeIntervalSince1970: 0)
    XCTAssertTrue(feed.take(now: start))
    XCTAssertFalse(feed.take(now: start.addingTimeInterval(1)))
    XCTAssertTrue(feed.take(now: start.addingTimeInterval(2)))
    XCTAssertFalse(feed.take(now: start.addingTimeInterval(3.5)))
  }
}
