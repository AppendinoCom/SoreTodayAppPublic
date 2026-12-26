import ActivityKit
import Foundation
import UIKit

/// P2: keeps a Live Activity for the running workout on the lock screen,
/// fed by the state the phone sends the watch (strength: exercise and set)
/// and by the watch's live readings (cardio: zone, heart rate, segment),
/// with the rest the phone's rest timer runs (strength). Updates go out at
/// most every few seconds, the last one held back going out when the gap
/// is over; a rest that starts, changes or stops goes out at once.
/// Countdowns run by themselves.
///
/// Its lifetime follows `LiveActivityRules` (docs/WATCH_APP.md, "Live
/// Activity lifetime"): it starts once something was done in the workout,
/// each update carries a stale date, every state from the phone ends the
/// activities of workouts no longer open (those a killed app left behind
/// included), a return to the foreground refreshes it, and
/// `applicationWillTerminate` ends them all.
@available(iOS 16.2, *)
final class LiveActivityController {
  private typealias Attributes = WorkoutActivityAttributes
  private var activity: Activity<Attributes>?
  /// The last content shown and whether it was a cardio reading, for a
  /// refresh with a new stale date.
  private var lastShown: (state: Attributes.ContentState, isCardio: Bool)?
  /// The exercise and set of the open strength workout, for a rest that
  /// starts or stops between two states.
  private var strength: (id: String, name: String, title: String, detail: String)?
  /// The rest the phone's timer runs; it shows only in its own workout.
  private var rest: LiveActivityRules.Rest?
  private var heldBack: DispatchWorkItem?
  private var lastUpdate = Date.distantPast
  private var lastLive = Date.distantPast
  /// Workouts the phone ended: a late live reading must not show them again.
  private var ended: Set<String> = []
  private static let minimumGap: TimeInterval = 3
  private var foreground: NSObjectProtocol?

  init() {
    foreground = NotificationCenter.default.addObserver(
      forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main
    ) { [weak self] _ in self?.refresh() }
  }

  /// A state for the watch: starts, updates or ends the activity.
  func update(state json: String) {
    guard let object = Self.object(json) else { return }
    Words.keep(object["language"] as? String)
    let workout = object["workout"] as? [String: Any]
    let isOpen = workout?["finished"] as? Bool != true
    let openId = isOpen ? workout?["id"] as? String : nil
    // While the watch sends live cardio readings, they own the activity.
    if openId != nil && Date().timeIntervalSince(lastLive) < 15 { return }
    adopt(openWorkoutId: openId)
    guard let workout, let id = openId else {
      strength = nil
      return
    }
    ended.remove(id)
    let (title, detail) = Self.strengthLine(workout)
    strength = (id, workout["name"] as? String ?? Words.now.workout, title, detail)
    // Opening a workout alone does not put it on the lock screen.
    if activity == nil && !LiveActivityRules.hasWork(workout) { return }
    showStrength(force: false)
  }

  /// The rest the phone's timer runs (`nil`: none). Only an activity there
  /// is shows it: a rest alone does not start one.
  func update(rest json: String?) {
    rest = LiveActivityRules.rest(json: json)
    guard activity != nil, Date().timeIntervalSince(lastLive) >= 15 else { return }
    showStrength(force: true)
  }

  /// The strength workout as it stands now, with its rest while it runs.
  private func strengthState() -> Attributes.ContentState? {
    guard let strength else { return nil }
    return .init(
      title: strength.title, detail: strength.detail,
      restEndsAt: LiveActivityRules.restEnd(rest, workoutId: strength.id, now: Date()),
      language: Words.now.language)
  }

  private func showStrength(force: Bool) {
    guard let strength, let state = strengthState() else { return }
    show(id: strength.id, name: strength.name, state: state, isCardio: false, force: force)
  }

  /// A live cardio reading from the watch.
  func update(live json: String) {
    guard let live = Self.object(json), let id = live["workoutId"] as? String,
      !ended.contains(id)
    else { return }
    lastLive = Date()
    var detail: [String] = []
    if let segment = live["segment"] as? Int, let count = live["segments"] as? Int {
      detail.append(Words.now.of(index: "\(segment)", count: "\(count)"))
    }
    if live["paused"] as? Bool == true { detail.append(Words.now.paused) }
    let endsAt = (live["left"] as? Int).map { Date().addingTimeInterval(TimeInterval($0)) }
    show(
      id: id, name: activity?.attributes.workoutName ?? Words.now.cardio,
      state: .init(
        title: live["title"] as? String ?? Words.now.cardio, detail: detail.joined(separator: " · "),
        zone: live["zone"] as? Int, heartRate: live["hr"] as? Int, endsAt: endsAt,
        language: Words.now.language),
      isCardio: true, force: false)
  }

  /// Keeps the activity of [openWorkoutId] (one a killed app left behind
  /// is taken over) and ends every other.
  private func adopt(openWorkoutId: String?) {
    let all = Activity<Attributes>.activities.filter {
      $0.activityState == .active || $0.activityState == .stale
    }
    let plan = LiveActivityRules.reconcile(
      existing: all.map { $0.attributes.workoutId }, openWorkoutId: openWorkoutId)
    for index in plan.end {
      if let id = all[index].attributes.workoutId { ended.insert(id) }
      Self.end(all[index])
    }
    activity = plan.keep.map { all[$0] }
    if activity == nil {
      lastShown = nil
      heldBack?.cancel()
    }
  }

  /// Shows [state] in the activity of workout [id], starting it if need
  /// be. An update within `minimumGap` of the last one is held back until
  /// the gap is over, unless [force]d.
  private func show(
    id: String, name: String, state: Attributes.ContentState, isCardio: Bool, force: Bool
  ) {
    guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
    lastShown = (state, isCardio)
    let content = Self.content(state, isCardio: isCardio)
    if let activity, activity.attributes.workoutId == id {
      let wait = Self.minimumGap - Date().timeIntervalSince(lastUpdate)
      if wait > 0 && !force {
        holdBack(for: wait)
        return
      }
      heldBack?.cancel()
      lastUpdate = Date()
      Task { await activity.update(content) }
      return
    }
    if let activity { Self.end(activity) }
    lastUpdate = Date()
    activity = try? Activity.request(
      attributes: Attributes(workoutName: name, startedAt: Date(), workoutId: id),
      content: content)
  }

  /// Sends the latest state once the gap after the last update is over.
  private func holdBack(for wait: TimeInterval) {
    guard heldBack == nil || heldBack?.isCancelled == true else { return }
    let item = DispatchWorkItem { [weak self] in
      self?.heldBack = nil
      self?.refresh()
    }
    heldBack = item
    DispatchQueue.main.asyncAfter(deadline: .now() + wait, execute: item)
  }

  /// Back in the foreground: the activity shown is live again, with a new
  /// stale date (an app left in the background lets it go stale) and the
  /// rest as it stands now.
  func refresh() {
    guard let activity, let lastShown else { return }
    heldBack?.cancel()
    lastUpdate = Date()
    let state = lastShown.isCardio ? lastShown.state : strengthState() ?? lastShown.state
    let content = Self.content(state, isCardio: lastShown.isCardio)
    Task { await activity.update(content) }
  }

  /// Ends every activity of the app, waiting a moment for iOS to take it:
  /// for `applicationWillTerminate`, after which no code runs.
  func endAllNow() {
    activity = nil
    lastShown = nil
    heldBack?.cancel()
    let all = Activity<Attributes>.activities
    guard !all.isEmpty else { return }
    let done = DispatchSemaphore(value: 0)
    Task.detached {
      for activity in all { await activity.end(nil, dismissalPolicy: .immediate) }
      done.signal()
    }
    _ = done.wait(timeout: .now() + 2)
  }

  private static func content(_ state: Attributes.ContentState, isCardio: Bool)
    -> ActivityContent<Attributes.ContentState>
  {
    ActivityContent(
      state: state,
      staleDate: LiveActivityRules.staleDate(
        now: Date(), isCardio: isCardio, restEndsAt: state.restEndsAt))
  }

  private static func end(_ activity: Activity<Attributes>) {
    Task { await activity.end(nil, dismissalPolicy: .immediate) }
  }

  /// The exercise and `Set 2/4` of the set the phone would do next.
  static func strengthLine(_ workout: [String: Any]) -> (String, String) {
    guard let current = workout["current"] as? [String: Any],
      let key = current["exerciseKey"] as? String,
      let exercises = workout["exercises"] as? [[String: Any]],
      let exercise = exercises.first(where: { $0["key"] as? String == key })
    else { return (workout["name"] as? String ?? Words.now.workout, Words.now.done) }
    let type = current["setType"] as? String ?? "working"
    let index = current["index"] as? Int ?? 0
    let count = (exercise["sets"] as? [[String: Any]] ?? []).filter { $0["type"] as? String == type }
      .count
    let number = "\(index + 1)"
    let label =
      type == "warmup"
      ? Words.now.warmupNumber(index: number, count: "\(count)")
      : Words.now.setNumber(index: number, count: "\(count)")
    return (exercise["name"] as? String ?? "", label)
  }

  private static func object(_ json: String) -> [String: Any]? {
    json.data(using: .utf8).flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
  }
}
