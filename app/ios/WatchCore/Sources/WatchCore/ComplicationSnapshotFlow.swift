import Foundation

extension ComplicationSnapshot {
  /// The snapshot for the watch app's state: the workout in progress, else
  /// today's program day.
  public static func of(flow: WorkoutFlow?, today: TodayView?) -> ComplicationSnapshot {
    guard let flow else {
      return ComplicationSnapshot(
        today: today.map { day in day.week.map { "\(day.name) · " + Words.now.week(week: "\($0)") } ?? day.name })
    }
    var snapshot = ComplicationSnapshot(exercise: flow.currentExercise?.name ?? flow.view.name)
    if let exercise = flow.currentExercise, let set = flow.currentSet {
      let same = exercise.sets.filter { $0.type == set.type }
      let index = "\(set.index + 1)"
      let count = "\(same.count)"
      snapshot.set =
        set.isWarmup
        ? Words.now.warmupNumberShort(index: index, count: count)
        : Words.now.setNumber(index: index, count: count)
    }
    if case .rest(let endsAt, _) = flow.phase { snapshot.restEndsAt = endsAt }
    return snapshot
  }
}
