import Foundation

/// The pages of a workout on the watch, swiped sideways as in Apple's
/// Workout app (docs/watch/protocol.md, "Pages"): the exercise's detail on
/// the left, the main action in the middle (the default), the stats and
/// then the media controls on the right.
public enum WorkoutPage: Int, CaseIterable, Hashable {
  /// The exercise in focus: plan, notes, its sets, last time; the other
  /// exercises to jump to. For cardio: the controls and the session plan.
  case detail
  /// What the lifter does now: the set, the finish step, the rest, the
  /// next exercise, the cardio session.
  case main
  /// Elapsed time, heart rate, volume, sets done; zones for cardio.
  case stats
  /// The system's Now Playing.
  case media
}

/// The moment the main page shows: it changes when a new set comes up, a
/// rest starts or ends, the focus moves to another exercise, or the
/// workout reaches its end. The watch goes back to the main page whenever
/// it changes (`returnsToMain`), and when the wrist is raised. A Crown
/// turn on a wheel, a rest moved by 15 s or a pick of Suggested or Last
/// time is the same moment: the lifter is there already.
public struct MainMoment: Equatable {
  public var phase: String
  public var set: SetRef?

  public init(_ flow: WorkoutFlow?) {
    guard let flow else {
      phase = "none"
      set = nil
      return
    }
    set = flow.cursor
    switch flow.phase {
    // The finish step is the set's own: opened on the main page.
    case .set, .finish: phase = "set"
    case .timing: phase = "timing"
    case .rest(_, let next): phase = "rest"; set = next
    case .nextExercise: phase = "next"
    case .summary: phase = "summary"
    }
  }

  public init(cardio: CardioFlow?) {
    phase = cardio.map { "cardio \($0.index) \($0.isPaused)" } ?? "none"
    set = nil
  }

  /// Whether the page shown goes back to the main one when the moment
  /// moves from [before] to [after].
  public static func returnsToMain(from before: MainMoment, to after: MainMoment) -> Bool {
    before != after
  }
}

/// The stats page's figures (W·stats): what has data, nothing else.
public struct WorkoutStatsLine: Equatable {
  /// Kilograms × reps of the working sets; `nil` before any weight.
  public var volumeKg: Double?
  /// Working sets done of all; `nil` without any.
  public var sets: (done: Int, total: Int)?

  public static func == (a: WorkoutStatsLine, b: WorkoutStatsLine) -> Bool {
    a.volumeKg == b.volumeKg && a.sets?.done == b.sets?.done && a.sets?.total == b.sets?.total
  }
}

extension WorkoutFlow {
  /// The phone's count (`stats`) with the sets logged here that the phone
  /// has not taken in yet; an older phone sends none, and the watch
  /// counts its own view (`FlowSummary`).
  public var statsLine: WorkoutStatsLine {
    var volume: Double
    var done: Int
    var total: Int
    if let stats = view.stats {
      volume = stats.volumeKg
      done = stats.setsDone
      total = stats.setsTotal
      // A set logged here that the phone's count has not taken in yet.
      for (ref, values) in localLogs where set(ref)?.isWarmup == false && set(ref)?.logged == nil {
        volume += (values.weight ?? 0) * Double(values.reps ?? 0)
        done += 1
      }
      total = max(total, done)
    } else {
      let summary = FlowSummary(self, now: view.startedAt)
      volume = summary.volumeKg
      done = summary.sets
      total = view.exercises.filter { !$0.skipped }.flatMap(\.sets).filter { !$0.isWarmup }.count
    }
    return WorkoutStatsLine(
      volumeKg: volume > 0 ? volume : nil,
      sets: total > 0 ? (done, total) : nil)
  }
}

extension Display {
  /// `3 × 8–10 · RIR 2`, `4 × 6`, `3 × 0:45`; nil without a plan.
  public static func planLine(_ plan: PlanView?) -> String? {
    guard let plan, plan.sets > 0 else { return nil }
    var line = "\(plan.sets) ×"
    if let low = plan.repsMin, let high = plan.repsMax {
      line += low == high ? " \(low)" : " \(low)–\(high)"
    } else if let seconds = plan.seconds {
      line += " \(clock(seconds))"
    } else if let text = plan.repsText {
      line += " \(text)"
    } else {
      line = Words.now.setCount(plan.sets)
    }
    if let rir = plan.rir {
      line += " · RIR \(number(rir))"
      if let high = plan.rirMax, high != rir { line += "–\(number(high))" }
    }
    return line
  }

  /// `4,320 kg` (the workout's unit).
  public static func volume(_ kg: Double, unit: String, perKg: Double) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.maximumFractionDigits = 0
    formatter.locale = Words.now.locale
    let shown = formatter.string(from: NSNumber(value: (kg * perKg).rounded())) ?? "0"
    return "\(shown) \(Words.now.unit(unit))"
  }
}

/// One set of the detail page: where it stands and what it is.
public struct DetailSetRow: Equatable {
  public enum State: Equatable { case done, current, upcoming, passed }
  public var label: String
  public var state: State
  public var isWarmup: Bool
  /// Logged values when done, else what it starts from.
  public var values: SetValues?
  public var last: SetValues?
}

extension WorkoutFlow {
  /// The sets of the exercise in focus for the detail page, in order.
  public var detailRows: [DetailSetRow] {
    guard let exercise = currentExercise else { return [] }
    // During a rest the set after it is the one on now.
    var restNext: SetRef?
    if case .rest(_, let next) = phase { restNext = next }
    return exercise.sets.map { set in
      let ref = SetRef(exerciseKey: exercise.key, setType: set.type, index: set.index)
      let state: DetailSetRow.State =
        isLogged(ref) ? .done
        : ref == restNext ?? cursor ? .current
        : skipped.contains(ref) || exercise.isClosed ? .passed
        : .upcoming
      return DetailSetRow(
        label: Display.setLabel(set, in: exercise),
        state: state,
        isWarmup: set.isWarmup,
        values: loggedValues(ref) ?? upcomingValues(ref),
        last: set.last.flatMap { $0.isEmpty ? nil : $0 })
    }
  }
}
