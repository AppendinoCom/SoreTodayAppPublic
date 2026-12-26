import XCTest

@testable import WatchCore

final class OfflineTests: XCTestCase {
  private var previewJSON: String {
    // The phone's state with no workout open: the preview has an empty id
    // and the day it is made from.
    let workout = phoneJSON.components(separatedBy: #""workout":"#)[1]
    let body = String(workout.dropLast(1)).replacingOccurrences(
      of: #""id":"w1""#, with: #""id":"","day":{"program":"p","cycle":1,"week":3,"day":"d1"}"#)
    return #"{"v":1,"workout":null,"today":{"name":"Push A","exerciseCount":2},"preview":"#
      + body + "}"
  }

  func testStartsAloneFromThePreviewUnderItsOwnId() throws {
    let preview = try XCTUnwrap(PhoneState.decode(previewJSON)?.preview)
    XCTAssertEqual(preview.day, DayRef(program: "p", cycle: 1, week: 3, day: "d1"))
    let later = t0.addingTimeInterval(3600)
    let flow = WorkoutFlow.startedAlone(from: preview, id: "watch-1", now: later)
    XCTAssertEqual(flow.view.id, "watch-1")
    XCTAssertEqual(flow.view.startedAt, later)
    XCTAssertEqual(flow.cursor, ref(press, "warmup", 0))
  }

  func testKnowsItselfInAMergedPhoneWorkout() throws {
    let preview = try XCTUnwrap(PhoneState.decode(previewJSON)?.preview)
    let flow = WorkoutFlow.startedAlone(from: preview, id: "watch-1", now: t0)
    var phone = phoneView()
    XCTAssertFalse(flow.isSame(as: phone))
    phone.aliases = ["watch-1"]
    XCTAssertTrue(flow.isSame(as: phone))
    phone.aliases = nil
    phone.id = "watch-1"
    XCTAssertTrue(flow.isSame(as: phone))
  }

  func testTheStartEventCarriesTheDay() throws {
    let day = DayRef(program: "p", cycle: 1, week: 3, day: "d1")
    let json = WatchEvent.workoutStarted("watch-1", day: day, at: t0).json()
    let object = try XCTUnwrap(
      JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any])
    XCTAssertEqual(object["kind"] as? String, "workoutStarted")
    XCTAssertEqual(object["workoutId"] as? String, "watch-1")
    XCTAssertEqual((object["day"] as? [String: Any])?["week"] as? Int, 3)
  }

  func testKeepsOnlyAStateWithAPreview() throws {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(
      "snapshot-\(UUID().uuidString).json")
    defer { try? FileManager.default.removeItem(at: url) }
    XCTAssertFalse(PhoneSnapshot.keep(phoneJSON, at: url))
    XCTAssertNil(PhoneSnapshot.load(from: url))
    XCTAssertTrue(PhoneSnapshot.keep(previewJSON, at: url))
    XCTAssertEqual(PhoneSnapshot.load(from: url)?.preview?.day?.week, 3)
  }
}
