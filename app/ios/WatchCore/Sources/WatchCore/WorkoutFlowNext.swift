import Foundation

/// What the rest screen says comes next (W5), so the lifter can load it
/// while resting: the exercise, the set, its target and its RIR.
public struct NextSetLine: Equatable {
  /// The exercise's name.
  public var exercise: String
  /// The next set is the first of another exercise.
  public var isNewExercise: Bool
  /// "Warm-up 2 of 2", "Set 2 of 3".
  public var label: String
  /// "32.5 kg × 8", "BW × 12", "Green × 12": what Done will log.
  public var target: String
  /// "RIR 2" where the plan sets it; never on a warm-up.
  public var rir: String?
  public var isWarmup: Bool
}

extension WorkoutFlow {
  /// The values the set screen will show for [ref] when it comes up: what
  /// was typed on the phone for it (`enteredValues`) over what it starts
  /// from otherwise (`startValues`).
  public func upcomingValues(_ ref: SetRef) -> SetValues? {
    let start = startValues(ref)
    guard let entered = enteredValues(ref) else { return start }
    return WorkoutFlow.merging(entered, over: start)
  }

  /// What [ref] starts from leaving the phone's typing aside: last time
  /// when picked (W3) or with no suggestion, else the phone's suggestion,
  /// the weight of today's earlier set filling one without a weight. The
  /// weight is the phone's own (rounded there), never computed here.
  public func startValues(_ ref: SetRef) -> SetValues? {
    guard let set = set(ref) else { return nil }
    // Last time where picked, or where there is no suggestion.
    if let last = set.last, !last.isEmpty,
      lastTimeKeys.contains(ref.exerciseKey) || set.suggested.isEmpty
    {
      return last
    }
    var suggested = set.suggested
    if set.isEditable, suggested.weight == nil, suggested.weightText == nil {
      suggested.weight = weightLoggedBefore(ref)
    }
    return suggested
  }

  /// The set after the rest, looked up now (the phone may have logged one
  /// meanwhile); `nil` when nothing is left: the rest follows the last set.
  public var nextSetLine: NextSetLine? {
    guard var line = setAfterRest.flatMap(line(for:)) else { return nil }
    // A rest of the phone's over the next exercise's Start leads to it.
    if case .nextExercise = restReturn { line.isNewExercise = true }
    return line
  }

  /// The rest screen's line for the set [ref].
  public func line(for ref: SetRef) -> NextSetLine? {
    guard let exercise = exercise(ref.exerciseKey), let set = set(ref),
      let values = upcomingValues(ref)
    else { return nil }
    return NextSetLine(
      exercise: exercise.name,
      isNewExercise: ref.exerciseKey != cursor?.exerciseKey,
      label: Display.setLabel(set, in: exercise),
      target: Display.target(values, unit: view.unit, perKg: view.perKg),
      rir: set.isWarmup ? nil : set.rir.map { "RIR \(Display.number($0))" },
      isWarmup: set.isWarmup)
  }
}
