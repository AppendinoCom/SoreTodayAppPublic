import XCTest
@testable import WatchCore

final class ComplicationSnapshotTests: XCTestCase {
  func testWithoutAWorkoutItShowsTodaysDay() {
    let today = TodayView(name: "Push A", exerciseCount: 6, week: 3)
    let snapshot = ComplicationSnapshot.of(flow: nil, today: today)
    XCTAssertEqual(snapshot.today, "Push A · Week 3")
    XCTAssertFalse(snapshot.isInWorkout)
  }

  func testDuringAWorkoutTheSetAndTheRest() {
    var flow = WorkoutFlow(view: phoneView())
    XCTAssertEqual(ComplicationSnapshot.of(flow: flow, today: nil).set, "W1/1")
    _ = flow.done(now: t0)
    let resting = ComplicationSnapshot.of(flow: flow, today: nil)
    XCTAssertEqual(resting.exercise, "Incline DB Press")
    XCTAssertEqual(resting.restEndsAt, t0 + 30)
    flow.endRest()
    XCTAssertEqual(ComplicationSnapshot.of(flow: flow, today: nil).set, "Set 1/2")
  }

  func testItSavesOnlyWhenSomethingChanged() throws {
    let defaults = try XCTUnwrap(UserDefaults(suiteName: "complication-test-\(UUID())"))
    let snapshot = ComplicationSnapshot(today: "Push A")
    XCTAssertTrue(snapshot.save(to: defaults))
    XCTAssertFalse(snapshot.save(to: defaults))
    XCTAssertEqual(ComplicationSnapshot.load(from: defaults), snapshot)
  }
}
