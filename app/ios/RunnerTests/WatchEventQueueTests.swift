import XCTest

@testable import Runner

/// The phone's queue of the watch's events (`WatchEventQueue`).
class WatchEventQueueTests: XCTestCase {
  private func file() -> URL {
    FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString).appendingPathExtension("json")
  }

  func testARepeatIsDropped() {
    let queue = WatchEventQueue(file: file())
    XCTAssertTrue(queue.append(#"{"id":"e1"}"#))
    XCTAssertFalse(queue.append(#"{"id":"e1"}"#))
    XCTAssertEqual(queue.takeAll(), [#"{"id":"e1"}"#])
  }

  /// The watch sends each event over the mirror and WatchConnectivity; the
  /// second copy may come after the app was started again.
  func testARepeatIsDroppedAfterTheAppStartedAgain() {
    let url = file()
    XCTAssertTrue(WatchEventQueue(file: url).append(#"{"id":"e1"}"#))
    _ = WatchEventQueue(file: url).takeAll()
    let again = WatchEventQueue(file: url)
    XCTAssertFalse(again.append(#"{"id":"e1"}"#))
    XCTAssertTrue(again.isEmpty)
  }
}
