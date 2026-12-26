import XCTest

@testable import Runner

/// The lifetime of the workout's Live Activity (`LiveActivityRules`).
class LiveActivityRulesTests: XCTestCase {

  func testKeepsTheActivityOfTheOpenWorkoutAndEndsTheRest() {
    let plan = LiveActivityRules.reconcile(
      existing: ["old", "w1", nil, "w1"], openWorkoutId: "w1")
    XCTAssertEqual(plan.keep, 1)
    XCTAssertEqual(plan.end, [0, 2, 3])
  }

  func testEndsEveryActivityWhenNoWorkoutIsOpen() {
    let plan = LiveActivityRules.reconcile(existing: ["w1", nil], openWorkoutId: nil)
    XCTAssertNil(plan.keep)
    XCTAssertEqual(plan.end, [0, 1])
  }

  func testAKilledAppsActivityOfAnotherWorkoutEnds() {
    let plan = LiveActivityRules.reconcile(existing: ["gone"], openWorkoutId: "w2")
    XCTAssertNil(plan.keep)
    XCTAssertEqual(plan.end, [0])
  }

  func testStaleDatesAreBounded() {
    let now = Date(timeIntervalSince1970: 1000)
    XCTAssertEqual(
      LiveActivityRules.staleDate(now: now, isCardio: false), now.addingTimeInterval(15 * 60))
    XCTAssertEqual(
      LiveActivityRules.staleDate(now: now, isCardio: true), now.addingTimeInterval(2 * 60))
  }

  func testAWorkoutOnlyOpenedHasNoWork() {
    let workout: [String: Any] = [
      "exercises": [
        ["skipped": false, "sets": [["logged": NSNull()], ["type": "working"]]]
      ]
    ]
    XCTAssertFalse(LiveActivityRules.hasWork(workout))
    XCTAssertFalse(LiveActivityRules.hasWork([:]))
  }

  func testALoggedSetASkipOrACompletedExerciseIsWork() {
    let logged: [String: Any] = ["exercises": [["sets": [["logged": ["reps": 8]]]]]]
    let skipped: [String: Any] = ["exercises": [["skipped": true, "sets": []]]]
    let completed: [String: Any] = ["exercises": [["completed": true]]]
    XCTAssertTrue(LiveActivityRules.hasWork(logged))
    XCTAssertTrue(LiveActivityRules.hasWork(skipped))
    XCTAssertTrue(LiveActivityRules.hasWork(completed))
  }

  func testDuringARestTheActivityGoesStaleAtItsEnd() {
    let now = Date(timeIntervalSince1970: 1000)
    let restEnd = now.addingTimeInterval(90)
    XCTAssertEqual(
      LiveActivityRules.staleDate(now: now, isCardio: false, restEndsAt: restEnd), restEnd)
    // A rest longer than the usual quarter of an hour keeps the usual.
    XCTAssertEqual(
      LiveActivityRules.staleDate(
        now: now, isCardio: false, restEndsAt: now.addingTimeInterval(20 * 60)),
      now.addingTimeInterval(15 * 60))
    // A rest already over changes nothing.
    XCTAssertEqual(
      LiveActivityRules.staleDate(now: now, isCardio: false, restEndsAt: now),
      now.addingTimeInterval(15 * 60))
  }

  func testTheRestComesAsItsWorkoutAndEndInMilliseconds() {
    let rest = LiveActivityRules.rest(json: #"{"workoutId":"w1","endsAt":1765274490123}"#)
    XCTAssertEqual(rest?.workoutId, "w1")
    XCTAssertEqual(rest?.endsAt, Date(timeIntervalSince1970: 1_765_274_490.123))
    XCTAssertNil(LiveActivityRules.rest(json: nil))
    XCTAssertNil(LiveActivityRules.rest(json: "{}"))
  }

  func testOnlyARunningRestOfTheWorkoutShows() {
    let now = Date(timeIntervalSince1970: 1000)
    let rest = LiveActivityRules.Rest(workoutId: "w1", endsAt: now.addingTimeInterval(30))
    XCTAssertEqual(
      LiveActivityRules.restEnd(rest, workoutId: "w1", now: now), now.addingTimeInterval(30))
    XCTAssertNil(LiveActivityRules.restEnd(rest, workoutId: "w2", now: now))
    XCTAssertNil(
      LiveActivityRules.restEnd(rest, workoutId: "w1", now: now.addingTimeInterval(30)))
    XCTAssertNil(LiveActivityRules.restEnd(nil, workoutId: "w1", now: now))
  }
}

/// What the activity shows (`ContentState.shown`).
@available(iOS 16.2, *)
class WorkoutActivityShownTests: XCTestCase {
  private typealias State = WorkoutActivityAttributes.ContentState
  private let now = Date(timeIntervalSince1970: 1000)

  func testARunningRestCountsDown() {
    let state = State(title: "Squat", detail: "Set 2/3", restEndsAt: now.addingTimeInterval(60))
    XCTAssertEqual(state.shown(isStale: false, now: now), state)
  }

  func testARestOverShowsTheNextSetWithoutATimer() {
    let state = State(title: "Squat", detail: "Set 2/3", restEndsAt: now)
    // The stale date was the rest's end: what iOS draws then.
    let shown = state.shown(isStale: true, now: now)
    XCTAssertEqual(shown, State(title: "Squat", detail: "Rest over · Set 2/3"))
    XCTAssertNil(shown.restEndsAt)
    XCTAssertEqual(state.shown(isStale: false, now: now.addingTimeInterval(5)), shown)
  }

  func testStaleWithoutARestSaysItIsNotUpdating() {
    let cardio = State(
      title: "Run", detail: "2 of 6", zone: 3, heartRate: 150, endsAt: now.addingTimeInterval(60))
    XCTAssertEqual(
      cardio.shown(isStale: true, now: now), State(title: "Run", detail: "Not updating · Open the app"))
    // A rest longer than the stale time: the app stopped updating first.
    let resting = State(title: "Squat", detail: "Set 2/3", restEndsAt: now.addingTimeInterval(60))
    XCTAssertEqual(
      resting.shown(isStale: true, now: now),
      State(title: "Squat", detail: "Not updating · Open the app"))
  }

  func testAFreshStateShowsAsItIs() {
    let state = State(title: "Squat", detail: "Set 2/3")
    XCTAssertEqual(state.shown(isStale: false, now: now), state)
  }
}

