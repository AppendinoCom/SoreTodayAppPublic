import Foundation

/// Values typed into the phone's row of a set before it is ticked
/// (docs/watch/protocol.md, `entered`): the set on the watch starts from
/// them, so what the phone shows is what Done here logs. Suggested and
/// Last time stay one tap away (`setEnteredAside`).
extension WorkoutFlow {
  /// What was typed on the phone for [ref], while the set starts from it:
  /// not logged, not set aside here.
  public func enteredValues(_ ref: SetRef) -> SetValues? {
    guard let typed = set(ref)?.entered, !typed.isEmpty, !isLogged(ref),
      !enteredAside.contains(ref)
    else { return nil }
    return typed
  }

  /// [typed] laid over [start]: a typed load replaces the load (by number
  /// or by name), a typed count, time, distance or RIR its own; the rest
  /// stays what the set starts from.
  public static func merging(_ typed: SetValues, over start: SetValues?) -> SetValues {
    var values = start ?? SetValues()
    if typed.weight != nil || typed.weightText != nil {
      values.weight = typed.weight
      values.weightText = typed.weightText
    }
    if let reps = typed.reps { values.reps = reps }
    if let seconds = typed.seconds { values.seconds = seconds }
    if let meters = typed.meters { values.meters = meters }
    if let rir = typed.rir { values.rir = rir }
    return values
  }

  /// The set on screen starts from the phone's typing, and the
  /// suggestion or last time would start it elsewhere: there is something
  /// to set aside for.
  public var canSetEnteredAside: Bool {
    guard phase == .set, let ref = cursor, let typed = enteredValues(ref),
      let start = startValues(ref), !start.isEmpty
    else { return false }
    return !StartChoice.same(WorkoutFlow.merging(typed, over: start), start)
  }

  /// A tap on "Entered on phone": the set on screen starts from the
  /// suggestion or last time instead, until the phone's typing changes.
  /// Nothing is sent: the phone's row keeps what was typed.
  public mutating func setEnteredAside() {
    guard canSetEnteredAside, let ref = cursor else { return }
    enteredAside.insert(ref)
    draft = nil
  }

  /// Back to what was typed on the phone for the set on screen.
  public mutating func useEntered() {
    guard phase == .set, let ref = cursor, enteredAside.contains(ref) else { return }
    enteredAside.remove(ref)
    draft = nil
  }

  /// A set aside stays aside while the phone's typing for it is the same;
  /// typed again (or cleared), the new typing counts.
  mutating func followPhoneEntered(from old: WorkoutView) {
    guard !enteredAside.isEmpty else { return }
    enteredAside = enteredAside.filter { ref in
      guard let now = set(ref)?.entered else { return false }
      return WorkoutFlow.entered(in: old, ref) == now
    }
  }

  static func entered(in view: WorkoutView, _ ref: SetRef) -> SetValues? {
    view.exercises.first { $0.key == ref.exerciseKey }?
      .sets.first { $0.type == ref.setType && $0.index == ref.index }?.entered
  }
}
