import Foundation
import WatchKit

/// A workout gone quiet (docs/watch/protocol.md): no word from the phone
/// and nothing done on the watch for a while, or a Health session with no
/// workout behind it. The watch asks "Still going?" and offers a way out
/// that works with the phone away; it never ends a workout by itself.
extension WatchStore {
  /// What the watch holds, for the question.
  var quietHolding: QuietWorkout.Holding {
    if let flow, finishedFlow == nil {
      if localWorkoutId != nil { return .aloneWorkout }
      let busy = flow.isBusy || cardio != nil || asksCardioEffort || cardioSummary != nil
      return .phoneWorkout(busy: busy)
    }
    if flow == nil, finishedFlow == nil, health.isRunning { return .orphanSession }
    return .nothing
  }

  func startQuietChecks() {
    quietTimer?.invalidate()
    quietTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
      Task { @MainActor in self?.checkQuiet() }
    }
  }

  /// Asks when it is time; on every check and on every wrist raise.
  func checkQuiet() {
    if flow != nil, contact.shouldAsk(now: now(), lastAsked: lastAsked) { askPhone() }
    guard !asksIfStillGoing else { return }
    let holding = quietHolding
    // Half way there, wake the phone app in case it was swiped away.
    if holding != .nothing, now().timeIntervalSince(quiet.lastSign) > QuietWorkout.quiet / 2 {
      link.ping()
    }
    guard quiet.shouldAsk(holding, now: now()) else { return }
    asksIfStillGoing = true
    WKInterfaceDevice.current().play(.notification)
  }

  /// Asks the phone app whether it is there (`hello`); a reply or an
  /// error sets the workout screen's hint. A reply also brings its state.
  func askPhone() {
    lastAsked = now()
    link.ping { [weak self] answered in
      guard let self else { return }
      if answered { contact.heard(at: now()) } else { contact.unanswered(at: now()) }
    }
  }

  func keepGoing() {
    asksIfStillGoing = false
    quiet.keepGoing(now: now())
  }

  /// End: the summary, whose Save keeps it in Health and tells the phone
  /// (queued while it is away). A session with no workout is saved as is.
  func endFromQuestion() {
    asksIfStillGoing = false
    if flow != nil {
      showSummary()
    } else {
      Task { _ = await health.finish(at: now()) }
    }
  }

  /// Discard (End → Discard): the Health session is dropped, nothing is
  /// saved, and the phone throws the workout away too, now or when its app
  /// next opens (the event waits in the queue).
  func discard() {
    guard let flow else { return }
    asksIfStillGoing = false
    let id = flow.view.id
    dropCardio()
    cancelRestTimers()
    markLocal(nil)
    setFlow(nil)
    health.discard()
    send(.workoutDiscarded(id, at: now()))
  }

  /// Stop on watch: the Health session ends without saving, the watch goes
  /// back to Start and leaves the phone's workout alone; Start follows it
  /// again. Nothing is sent: the phone keeps its workout.
  func stopOnWatch() {
    asksIfStillGoing = false
    if let id = (finishedFlow ?? flow)?.view.id {
      stoppedIds.insert(id)
      saveStopped()
      heldWorkout = lastState?.workout.flatMap { $0.id == id && !$0.finished ? $0 : nil }
    }
    dropCardio()
    cancelRestTimers()
    markLocal(nil)
    setFlow(nil)
    health.discard()
  }
}
