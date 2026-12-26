import Foundation

/// The watch's texts and numbers as the lifter reads them, in the
/// language of `Words.now`.
public enum Display {
  /// A weight in kilograms in the workout's unit: "32.5", "70".
  public static func weight(_ kg: Double, perKg: Double) -> String {
    number((kg * perKg * 10).rounded() / 10)
  }

  public static func number(_ value: Double) -> String {
    value == value.rounded() ? String(Int(value)) : String(format: "%.1f", locale: Words.now.locale, value)
  }

  /// The big line of the set screen: "32.5 kg × 8", "BW × 12", "Green × 12".
  public static func target(_ values: SetValues, unit: String, perKg: Double) -> String {
    let load: String
    if let text = values.weightText {
      load = text
    } else if let kg = values.weight, kg > 0 {
      load = "\(weight(kg, perKg: perKg)) \(Words.now.unit(unit))"
    } else if values.reps != nil {
      load = Words.now.bodyweight
    } else {
      load = ""
    }
    if let reps = values.reps { return load.isEmpty ? "× \(reps)" : "\(load) × \(reps)" }
    if let seconds = values.seconds { return load.isEmpty ? clock(seconds) : "\(load) · \(clock(seconds))" }
    return load
  }

  /// A short line without the unit: "30 × 9".
  public static func short(_ values: SetValues, perKg: Double) -> String {
    let load = values.weightText ?? values.weight.map { $0 > 0 ? weight($0, perKg: perKg) : Words.now.bodyweight } ?? Words.now.bodyweight
    if let reps = values.reps { return "\(load) × \(reps)" }
    if let seconds = values.seconds { return "\(load) · \(clock(seconds))" }
    return load
  }

  /// "1:05", "0:45"; "1:02:03" past an hour.
  public static func clock(_ seconds: Int) -> String {
    let s = max(0, seconds)
    let hours = s / 3600
    let minutes = (s % 3600) / 60
    let rest = s % 60
    return hours > 0
      ? String(format: "%d:%02d:%02d", hours, minutes, rest)
      : String(format: "%d:%02d", minutes, rest)
  }

  /// `850 m`, `3.42 km`.
  public static func distance(_ meters: Double) -> String {
    meters < 1000
      ? Words.now.unitMeters(count: "\(Int(meters.rounded()))") : kilometers(meters, "%.2f")
  }

  /// `3.4 km`, with as many decimals as [format] says.
  public static func kilometers(_ meters: Double, _ format: String) -> String {
    let words = Words.now
    return String(format: format, locale: words.locale, meters / 1000) + " " + words.unitKm
  }

  /// A pace in seconds per km: `5:12 /km`.
  public static func pace(_ secondsPerKm: Double) -> String {
    let total = Int(secondsPerKm.rounded())
    return String(format: "%d:%02d /", total / 60, total % 60) + Words.now.unitKm
  }

  /// The rest left, `1:05`, the same with the wrist down (W13): the
  /// lifter wants the seconds then too. While a workout session runs the
  /// system keeps updating the screen in Always On.
  public static func restClock(_ seconds: Int, dimmed: Bool) -> String {
    clock(seconds)
  }

  /// The span a rest countdown runs over at [now]: to [endsAt], empty once
  /// it is over (a `Text(timerInterval:)` needs an ordered range).
  public static func restInterval(now: Date, endsAt: Date) -> ClosedRange<Date> {
    min(now, endsAt)...endsAt
  }

  /// "Set 2 of 4", "Warm-up 1 of 2", "Drop set 1 of 1".
  public static func setLabel(_ set: SetView, in exercise: ExerciseView) -> String {
    let sameKind = exercise.sets.filter { $0.type == set.type }
    let words = Words.now
    let name: String
    switch set.type {
    case "warmup": name = words.typeWarmup
    case "working": name = words.typeSet
    case "drop": name = words.typeDrop
    case "partial": name = words.typePartial
    case "hold": name = words.typeHold
    case "myoRep": name = words.typeMyoRep
    default: name = words.typeExtra
    }
    return words.setOf(kind: name, index: "\(set.index + 1)", count: "\(sameKind.count)")
  }

  /// "8–10" for a rep range, nil for a single number or none.
  public static func repRange(_ set: SetView) -> String? {
    guard let min = set.repsMin, let max = set.repsMax, min != max else { return nil }
    return "\(min)–\(max)"
  }

  /// "Week 3 · 6 exercises".
  public static func todayLine(_ today: TodayView) -> String {
    let count = Words.now.exerciseCount(today.exerciseCount)
    return today.week.map { Words.now.week(week: "\($0)") + " · \(count)" } ?? count
  }
}

/// What a finished workout came to on the watch (W11).
public struct FlowSummary: Equatable {
  public var duration: Int
  public var sets: Int
  public var volumeKg: Double

  public init(_ flow: WorkoutFlow, now: Date) {
    duration = Int(now.timeIntervalSince(flow.view.startedAt))
    var sets = 0
    var volume = 0.0
    for exercise in flow.view.exercises {
      for set in exercise.sets where !set.isWarmup {
        let ref = SetRef(exerciseKey: exercise.key, setType: set.type, index: set.index)
        guard let values = flow.loggedValues(ref) else { continue }
        sets += 1
        volume += (values.weight ?? 0) * Double(values.reps ?? 0)
      }
    }
    self.sets = sets
    volumeKg = volume
  }
}
