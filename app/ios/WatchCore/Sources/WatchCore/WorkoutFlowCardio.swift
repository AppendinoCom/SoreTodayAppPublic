import Foundation

/// Cardio inside a workout (W12, W12·t): the open sets of a cardio
/// exercise become the segments of a session; what it came to is logged
/// set by set.
extension WorkoutFlow {
  /// Whether the set on screen belongs to a cardio exercise.
  public var isOnCardio: Bool { currentExercise?.cardio != nil }

  /// The segments still to do of the cardio exercise [key], in order.
  public func cardioSegments(of key: String) -> [CardioSegmentPlan] {
    guard let exercise = exercise(key), exercise.cardio != nil else { return [] }
    return exercise.sets.compactMap { set in
      let ref = SetRef(exerciseKey: key, setType: set.type, index: set.index)
      guard !isLogged(ref), !skipped.contains(ref) else { return nil }
      let pace = set.segment?.pace
      return CardioSegmentPlan(
        ref: ref,
        kind: set.segment?.kind ?? (set.isWarmup ? "warmup" : "steady"),
        seconds: set.suggested.seconds,
        meters: set.suggested.seconds == nil ? set.suggested.meters : nil,
        zone: set.segment?.zone,
        paceFrom: pace?.first,
        paceTo: pace?.last,
        goal: set.segment?.goal,
        zoneTo: set.segment?.zoneTo,
        guide: set.segment?.guide,
        round: set.segment?.round,
        rounds: set.segment?.rounds)
    }
  }

  /// Logs a finished session: one set per segment with its time, distance,
  /// heart rate and zone time; [effort] goes with the last. The flow goes
  /// on after the exercise. Returns the events for the phone.
  public mutating func logCardio(_ results: [SegmentResult], effort: Int?, now: Date)
    -> [WatchEvent]
  {
    var events: [WatchEvent] = []
    for (i, result) in results.enumerated() {
      var values = SetValues(seconds: result.seconds, meters: result.meters)
      values.hr = result.heartRate
      values.zones = result.zoneSeconds.contains { $0 > 0 } ? result.zoneSeconds : nil
      if i == results.count - 1 { values.effort = effort }
      localLogs[result.ref] = values
      events.append(.setLogged(view.id, result.ref, values, at: now))
    }
    draft = nil
    focus = .none
    if let last = results.last?.ref {
      // Segments not reached (an early end) are passed over.
      for open in cardioSegments(of: last.exerciseKey) { skipped.insert(open.ref) }
      guard let next = openAfter(last) else {
        cursor = nil
        phase = .summary
        return events
      }
      cursor = next
      phase = next.exerciseKey == last.exerciseKey ? .set : .nextExercise(next)
    }
    return events
  }
}
