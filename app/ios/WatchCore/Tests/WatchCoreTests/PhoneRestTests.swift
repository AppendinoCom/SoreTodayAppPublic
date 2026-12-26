import XCTest
@testable import WatchCore

/// A rest running on the phone, however it was started there (a set, the
/// Rest button), shows on the watch as a rest after Done does.
final class PhoneRestTests: XCTestCase {
  private func resting(_ view: WorkoutView, until ends: Date?) -> WorkoutView {
    var resting = view
    resting.restEndsAt = ends
    return resting
  }

  // The bug: Rest on the phone left the watch on the set.
  func testTheRestButtonOnThePhoneShowsTheRestOverTheSet() {
    var flow = WorkoutFlow(view: phoneView())
    let ends = t0.addingTimeInterval(150)
    flow.update(resting(phoneView(), until: ends), now: t0)
    XCTAssertEqual(flow.phase, .rest(endsAt: ends, next: ref(press, "warmup", 0)))
    XCTAssertEqual(flow.nextSetLine?.label, "Warm-up 1 of 1")
    flow.endRest()
    XCTAssertEqual(flow.phase, .set, "back to the set it interrupted")
    XCTAssertEqual(flow.cursor, ref(press, "warmup", 0))
  }

  func testTheRestOfASetLoggedOnThePhoneShowsWithTheNextSet() {
    var flow = WorkoutFlow(view: phoneView())
    var newer = phoneView()
    newer.exercises[0].sets[0].logged = SetValues(weight: 15, reps: 8)
    let ends = t0.addingTimeInterval(30)
    flow.update(resting(newer, until: ends), now: t0)
    XCTAssertEqual(flow.phase, .rest(endsAt: ends, next: ref(press, "working", 0)))
    XCTAssertEqual(flow.nextSetLine?.label, "Set 1 of 2")
    flow.endRest()
    XCTAssertEqual(flow.phase, .set)
    XCTAssertEqual(flow.cursor, ref(press, "working", 0))
  }

  func testARestOverTheNextExerciseGoesBackToItsStart() {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.jump(to: curl, now: t0)
    flow.update(phoneView(), now: t0)
    var waiting = flow
    waiting.phase = .nextExercise(ref(curl, "working", 0))
    waiting.update(resting(phoneView(), until: t0.addingTimeInterval(60)), now: t0)
    XCTAssertEqual(waiting.nextSetLine?.isNewExercise, true)
    waiting.endRest()
    XCTAssertEqual(waiting.phase, .nextExercise(ref(curl, "working", 0)))
  }

  func testMovedOnThePhoneTheRestTakesTheNewEnd() {
    var flow = WorkoutFlow(view: phoneView())
    flow.update(resting(phoneView(), until: t0.addingTimeInterval(150)), now: t0)
    let later = t0.addingTimeInterval(165)
    flow.update(resting(phoneView(), until: later), now: t0.addingTimeInterval(5))
    XCTAssertEqual(flow.phase, .rest(endsAt: later, next: ref(press, "warmup", 0)))
  }

  func testSkippedOnThePhoneTheWatchGoesBackToTheSet() {
    var flow = WorkoutFlow(view: phoneView())
    flow.update(resting(phoneView(), until: t0.addingTimeInterval(150)), now: t0)
    flow.update(phoneView(), now: t0.addingTimeInterval(20))
    XCTAssertEqual(flow.phase, .set)
    XCTAssertEqual(flow.cursor, ref(press, "warmup", 0))
  }

  func testSkipHereTellsThePhoneAndHoldsUntilThePhoneHasIt() throws {
    var flow = WorkoutFlow(view: phoneView())
    let ends = t0.addingTimeInterval(150)
    flow.update(resting(phoneView(), until: ends), now: t0)
    let event = try XCTUnwrap(flow.skipRest(now: t0.addingTimeInterval(10)))
    XCTAssertEqual(event.kind, "restChanged")
    XCTAssertEqual(event.workoutId, "w1")
    XCTAssertNil(event.endsAt, "no end: skipped")
    XCTAssertEqual(flow.phase, .set)
    // A state sent before the phone heard of the Skip brings it not back.
    flow.update(resting(phoneView(), until: ends), now: t0.addingTimeInterval(11))
    XCTAssertEqual(flow.phase, .set)
    // A new rest on the phone does show.
    flow.update(phoneView(), now: t0.addingTimeInterval(12))
    let next = t0.addingTimeInterval(200)
    flow.update(resting(phoneView(), until: next), now: t0.addingTimeInterval(13))
    XCTAssertEqual(flow.phase, .rest(endsAt: next, next: ref(press, "warmup", 0)))
  }

  func testTheCrownTellsThePhoneTheNewEnd() throws {
    var flow = WorkoutFlow(view: phoneView())
    let ends = t0.addingTimeInterval(150)
    flow.update(resting(phoneView(), until: ends), now: t0)
    let event = try XCTUnwrap(flow.extendRest(by: 15, now: t0))
    XCTAssertEqual(event.kind, "restChanged")
    XCTAssertEqual(event.endsAt, WireDates.format(ends.addingTimeInterval(15)))
    XCTAssertTrue(event.json().contains("\"endsAt\""))
    // The phone's state from before the Crown does not undo it.
    flow.update(resting(phoneView(), until: ends), now: t0.addingTimeInterval(1))
    XCTAssertEqual(flow.phase, .rest(endsAt: ends.addingTimeInterval(15), next: ref(press, "warmup", 0)))
  }

  func testARestAfterDoneHereFollowsThePhoneOnceThePhoneHasIt() {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.done(now: t0)
    guard case .rest(let own, _) = flow.phase else { return XCTFail("rests after Done") }
    // The phone has no rest yet (it has not applied the set): the watch's
    // own rest stays.
    var logged = phoneView()
    logged.exercises[0].sets[0].logged = SetValues(weight: 15, reps: 8)
    flow.update(logged, now: t0.addingTimeInterval(1))
    XCTAssertEqual(flow.phase.isRest, true)
    // The phone started it too, a moment later: one rest, the phone's end.
    let phoneEnd = own.addingTimeInterval(1)
    flow.update(resting(logged, until: phoneEnd), now: t0.addingTimeInterval(2))
    XCTAssertEqual(flow.phase, .rest(endsAt: phoneEnd, next: ref(press, "working", 0)))
    // Skipped on the phone: it ends here too.
    flow.update(logged, now: t0.addingTimeInterval(5))
    XCTAssertEqual(flow.phase, .set)
    XCTAssertEqual(flow.cursor, ref(press, "working", 0))
  }

  func testNoRestOverATimedSetOrTheSummaryAndNoneAlreadyOver() {
    var flow = WorkoutFlow(view: phoneView())
    flow.update(resting(phoneView(), until: t0.addingTimeInterval(-1)), now: t0)
    XCTAssertEqual(flow.phase, .set, "a rest already over is no rest")
    var timing = WorkoutFlow(view: phoneView())
    timing.phase = .timing(since: t0)
    timing.update(resting(phoneView(), until: t0.addingTimeInterval(60)), now: t0)
    XCTAssertEqual(timing.phase, .timing(since: t0))
  }

  func testAnOlderPhoneWithoutRestsChangesNothing() {
    var flow = WorkoutFlow(view: phoneView())
    _ = flow.done(now: t0)
    let before = flow.phase
    var logged = phoneView()
    logged.exercises[0].sets[0].logged = SetValues(weight: 15, reps: 8)
    flow.update(logged, now: t0.addingTimeInterval(1))
    XCTAssertEqual(flow.phase, before)
  }

  func testTheRestEndIsReadFromTheState() {
    let json = phoneJSON.replacingOccurrences(
      of: "\"finished\":false,",
      with: "\"finished\":false,\"restEndsAt\":\"2026-12-09T17:02:30.500Z\",")
    let view = PhoneState.decode(json)?.workout
    XCTAssertEqual(view?.restEndsAt, WireDates.parse("2026-12-09T17:02:30.500Z"))
    XCTAssertNil(phoneView().restEndsAt)
  }
}

/// The wrist feels the end of every rest (W5).
final class RestCueTests: XCTestCase {
  func testATapTenSecondsBeforeAndTheEndAtTheEnd() {
    let plan = RestCue.plan(endsAt: t0.addingTimeInterval(90), now: t0)
    XCTAssertEqual(plan.map(\.cue), [.soon, .end])
    XCTAssertEqual(plan.map(\.after), [80, 90])
  }

  func testAShortRestHasOnlyItsEnd() {
    let plan = RestCue.plan(endsAt: t0.addingTimeInterval(5), now: t0)
    XCTAssertEqual(plan.map(\.cue), [.end])
    XCTAssertEqual(RestCue.plan(endsAt: t0.addingTimeInterval(-2), now: t0).map(\.after), [0])
  }

  func testARestStoppedAtItsEndRanOutOneStoppedEarlierWasSkipped() {
    let ends = t0.addingTimeInterval(60)
    XCTAssertTrue(RestCue.ranOut(endsAt: ends, now: ends))
    XCTAssertTrue(RestCue.ranOut(endsAt: ends, now: ends.addingTimeInterval(-2)))
    XCTAssertFalse(RestCue.ranOut(endsAt: ends, now: ends.addingTimeInterval(-20)))
  }
}
