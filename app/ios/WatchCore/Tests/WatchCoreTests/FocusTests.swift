import XCTest
@testable import WatchCore

/// The watch shows the exercise open on the phone (`current`), not the
/// plan's first open one: the reported workout went 1, then 3, then 2.
final class FocusTests: XCTestCase {
  private let row = "d1.row/row"

  /// Press done, then curls and rows, each with two working sets; the
  /// phone's focus on [focus].
  private func view(focus: SetRef?, rowLogged: Int = 0, restEndsAt: Date? = nil) -> WorkoutView {
    var view = phoneView()
    for i in view.exercises[0].sets.indices {
      view.exercises[0].sets[i].logged = SetValues(weight: 30, reps: 8)
    }
    view.exercises[1].sets[0].rest = 90
    var rows = view.exercises[1]
    rows.key = row
    rows.name = "Row"
    for i in 0..<rowLogged { rows.sets[i].logged = SetValues(weight: 40, reps: 10) }
    view.exercises.append(rows)
    view.current = focus
    view.restEndsAt = restEndsAt
    return view
  }

  private func onCurls() -> WorkoutFlow {
    WorkoutFlow(view: view(focus: ref(curl, "working", 0)))
  }

  func testOpeningExercise3OnThePhoneMovesTheWatchToIt() {
    var flow = onCurls()
    XCTAssertEqual(flow.cursor, ref(curl, "working", 0))
    flow.update(view(focus: ref(row, "working", 0)), now: t0)
    XCTAssertEqual(flow.cursor, ref(row, "working", 0))
    XCTAssertEqual(flow.phase, .set)
    // A set of it logged on the phone: the watch stays on rows.
    flow.update(view(focus: ref(row, "working", 1), rowLogged: 1), now: t0)
    XCTAssertEqual(flow.cursor, ref(row, "working", 1))
  }

  func testDoneOnTheWatchLogsTheExerciseInFocus() throws {
    var flow = onCurls()
    flow.update(view(focus: ref(row, "working", 0)), now: t0)
    let event = try XCTUnwrap(flow.done(now: t0))
    XCTAssertEqual(event.exerciseKey, row)
    XCTAssertEqual(event.index, 0)
  }

  func testAStateLateToHearOfASetDoneHereDoesNotPullTheWatchBack() {
    var flow = onCurls()
    flow.update(view(focus: ref(row, "working", 0)), now: t0)
    _ = flow.done(now: t0)
    flow.endRest()
    XCTAssertEqual(flow.cursor, ref(row, "working", 1))
    // The phone has not heard of that set yet: its focus did not move.
    flow.update(view(focus: ref(row, "working", 0)), now: t0)
    XCTAssertEqual(flow.cursor, ref(row, "working", 1))
  }

  func testExercise3DoneTheWatchGoesBackTo2() {
    var flow = onCurls()
    flow.update(view(focus: ref(row, "working", 0)), now: t0)
    flow.update(view(focus: ref(curl, "working", 0), rowLogged: 2), now: t0)
    XCTAssertEqual(flow.cursor, ref(curl, "working", 0))
    XCTAssertEqual(flow.phase, .set)
  }

  func testOpenedMidRestTheRestRunsAndLeadsToTheNewExercise() {
    var flow = onCurls()
    _ = flow.done(now: t0)
    let ends = t0.addingTimeInterval(90)
    XCTAssertEqual(flow.phase, .rest(endsAt: ends, next: ref(curl, "working", 1)))
    flow.update(view(focus: ref(row, "working", 0)), now: t0.addingTimeInterval(5))
    XCTAssertEqual(flow.phase, .rest(endsAt: ends, next: ref(row, "working", 0)))
    XCTAssertEqual(flow.nextSetLine?.exercise, "Row")
    XCTAssertEqual(flow.nextSetLine?.isNewExercise, true)
    flow.endRest()
    XCTAssertEqual(flow.phase, .nextExercise(ref(row, "working", 0)))
  }

  func testATimedSetRunningIsNotInterrupted() {
    var flow = onCurls()
    flow.phase = .timing(since: t0)
    flow.update(view(focus: ref(row, "working", 0)), now: t0)
    XCTAssertEqual(flow.cursor, ref(curl, "working", 0))
  }

  func testPickingAnExerciseInTheOverviewAsksThePhoneToOpenIt() throws {
    var flow = onCurls()
    let event = try XCTUnwrap(flow.jump(to: row, now: t0))
    XCTAssertEqual(event.kind, "exerciseOpened")
    XCTAssertEqual(event.exerciseKey, row)
    XCTAssertEqual(flow.cursor, ref(row, "working", 0))
    XCTAssertNil(flow.jump(to: row, now: t0), "already there: nothing to tell")
    // The phone's focus comes after: the watch stays where it is.
    flow.update(view(focus: ref(row, "working", 0)), now: t0)
    XCTAssertEqual(flow.cursor, ref(row, "working", 0))
  }

  // Owner's rule: the watch follows the card he has open, even only to look.
  func testLookingAtAnotherExerciseAndBackMovesTheWatchThereAndBack() {
    var flow = onCurls()
    flow.update(view(focus: ref(row, "working", 0)), now: t0)
    XCTAssertEqual(flow.cursor, ref(row, "working", 0))
    XCTAssertEqual(flow.shownValues?.weight, 12, "row's own values")
    flow.update(view(focus: ref(curl, "working", 0)), now: t0)
    XCTAssertEqual(flow.cursor, ref(curl, "working", 0))
    XCTAssertEqual(flow.phase, .set)
  }

  // Owner's rule: a running rest is never cancelled, reset or hidden by a
  // switch; only what comes after it changes.
  func testSwitchingThereAndBackMidRestKeepsTheRestRunning() {
    var flow = onCurls()
    _ = flow.done(now: t0)
    let ends = t0.addingTimeInterval(90)
    flow.update(view(focus: ref(row, "working", 0)), now: t0.addingTimeInterval(10))
    XCTAssertEqual(flow.phase, .rest(endsAt: ends, next: ref(row, "working", 0)))
    flow.update(view(focus: ref(curl, "working", 1)), now: t0.addingTimeInterval(20))
    XCTAssertEqual(flow.phase, .rest(endsAt: ends, next: ref(curl, "working", 1)))
    XCTAssertEqual(flow.nextSetLine?.exercise, "Curl")
    flow.endRest()
    XCTAssertEqual(flow.cursor, ref(curl, "working", 1))
  }

  func testThePhonesRestSurvivesASwitchToo() {
    var flow = onCurls()
    let ends = t0.addingTimeInterval(120)
    flow.update(view(focus: ref(curl, "working", 0), restEndsAt: ends), now: t0)
    XCTAssertEqual(flow.phase, .rest(endsAt: ends, next: ref(curl, "working", 0)))
    flow.update(
      view(focus: ref(row, "working", 0), restEndsAt: ends), now: t0.addingTimeInterval(30))
    XCTAssertEqual(flow.phase, .rest(endsAt: ends, next: ref(row, "working", 0)))
    XCTAssertEqual(flow.nextSetLine?.exercise, "Row")
  }
}

