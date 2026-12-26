import Foundation

/// W15: a workout the watch starts with no phone in reach, from the
/// phone's last preview of today's day; the phone makes it later from the
/// queued events.
extension WorkoutFlow {
  /// The flow of [preview] started now under the watch's own [id].
  public static func startedAlone(from preview: WorkoutView, id: String, now: Date)
    -> WorkoutFlow
  {
    var view = preview
    view.id = id
    view.startedAt = now
    view.finished = false
    view.aliases = nil
    return WorkoutFlow(view: view)
  }

  /// Whether [state]'s workout is this one: the same id, or the phone's
  /// workout this one was merged into.
  public func isSame(as workout: WorkoutView) -> Bool {
    workout.id == view.id || (workout.aliases ?? []).contains(view.id)
  }
}

/// The phone's last state that carried a preview, kept on the watch so a
/// workout can start alone after the app was closed (W15).
public enum PhoneSnapshot {
  /// Keeps [json] when it is a state with a preview; whether it did.
  @discardableResult
  public static func keep(_ json: String, at url: URL) -> Bool {
    guard let state = PhoneState.decode(json), state.preview != nil else { return false }
    try? json.write(to: url, atomically: true, encoding: .utf8)
    return true
  }

  public static func load(from url: URL) -> PhoneState? {
    (try? String(contentsOf: url, encoding: .utf8)).flatMap(PhoneState.decode)
  }
}
