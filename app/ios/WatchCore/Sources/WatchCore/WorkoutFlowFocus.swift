import Foundation

/// The exercise in focus (docs/watch/protocol.md, `current`): the one the
/// phone's workout screen has open. The phone decides it; the watch
/// follows when it moves, and tells the phone when the lifter picks
/// another exercise here (the overview, W9).
extension WorkoutFlow {
  /// The phone's focus moved to another exercise since [before] (the
  /// `current` of the view before this one): the lifter opened another
  /// card there, or the exercise in focus was finished or skipped. The
  /// watch goes to that exercise's next open set.
  ///
  /// Only a change counts: while the phone's focus stays, the watch moves
  /// on by itself (Done, the rest, supersets), so a state that is late to
  /// hear of a set done here cannot pull the watch back.
  ///
  /// A rest on screen keeps running (it belongs to the set just done);
  /// what it leads to becomes the new exercise. A timed set that runs is
  /// not interrupted. Returns whether the watch moved.
  mutating func followPhoneFocus(changedFrom before: SetRef?) -> Bool {
    guard let focused = view.current, focused.exerciseKey != before?.exerciseKey,
      let target = isOpen(focused) ? focused : firstOpen(in: focused.exerciseKey)
    else { return false }
    if cursor?.exerciseKey == target.exerciseKey, phase != .summary { return false }
    switch phase {
    case .timing, .finish:
      // A set running by time, or one the lifter is saying the reps of.
      return false
    case .rest(let endsAt, _):
      cursor = target
      restReturn = .nextExercise(target)
      phase = .rest(endsAt: endsAt, next: target)
    case .set, .nextExercise, .summary:
      cursor = target
      phase = .set
      draft = nil
      focus = .none
    }
    return true
  }

  /// W9: goes to the first open set of the exercise [key], out of order,
  /// and asks the phone to open its card, so both work on it.
  public mutating func jump(to key: String, now: Date) -> WatchEvent? {
    guard let ref = firstOpen(in: key) else { return nil }
    let moves = ref.exerciseKey != cursor?.exerciseKey
    cursor = ref
    phase = .set
    draft = nil
    focus = .none
    return moves ? .exerciseOpened(view.id, key: key, at: now) : nil
  }
}
