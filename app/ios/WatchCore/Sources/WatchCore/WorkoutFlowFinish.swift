import Foundation

/// What the sets of an exercise start from (docs/watch/protocol.md,
/// `start` and `startChosen`): today's suggestion or last time.
public enum StartSource: String, Codable, Equatable {
  case suggested, last
}

/// The two starting points the set screen offers (W3): today's suggestion
/// and last time, and the one picked. Either may be missing; when both are
/// the same, one line is shown (`isSame`).
public struct StartChoice: Equatable {
  public var suggested: SetValues?
  public var last: SetValues?
  public var picked: StartSource
  /// Typed on the phone for this set, and what it starts from; `nil` when
  /// nothing was typed, or the lifter set it aside here.
  public var entered: SetValues? = nil
  /// Something was typed on the phone, set aside here for [picked].
  public var enteredAside = false

  /// The set starts from what was typed on the phone.
  public var usesEntered: Bool { entered != nil }

  /// Both are there and say the same: one line, nothing to pick.
  public var isSame: Bool {
    guard let suggested, let last else { return false }
    return StartChoice.same(suggested, last)
  }

  /// Something to pick: both are there and they differ.
  public var offersBoth: Bool { suggested != nil && last != nil && !isSame }

  /// The same weight (no weight is body weight), load, reps and time; RIR
  /// and the rest do not count.
  static func same(_ a: SetValues, _ b: SetValues) -> Bool {
    (a.weight ?? 0) == (b.weight ?? 0) && a.weightText == b.weightText && a.reps == b.reps
      && a.seconds == b.seconds && a.meters == b.meters
  }
}

/// The wheels of the finish step (W3·f): what the set came to. Each list
/// is `nil` where the set has no such value: no weight wheel for a set by
/// body weight with no weights, a load list instead of kilograms for a
/// choice exercise, no wheel at all for a set by time or distance.
public struct FinishWheels: Equatable {
  /// Counts from 0 up, the start well inside.
  public var reps: [Int]?
  /// Kilograms, lightest first, exactly as the phone sent them
  /// (`crownWeights`); 0 is no added weight.
  public var weights: [Double]?
  /// The load list's labels, easier to harder.
  public var choices: [String]?

  public var isEmpty: Bool { reps == nil && weights == nil && choices == nil }
}

extension WorkoutFlow {
  // MARK: What a set starts from

  /// The starting point picked for the exercise [key]: last time where
  /// the lifter (or the phone) picked it, else the suggestion.
  func pickedSource(_ key: String) -> StartSource {
    lastTimeKeys.contains(key) ? .last : .suggested
  }

  /// The set screen's two lines for the set on screen; `nil` off the set
  /// screen or with neither value.
  public var startChoice: StartChoice? {
    guard phase == .set, let ref = cursor, let set = set(ref) else { return nil }
    let suggested = set.suggested.isEmpty ? nil : set.suggested
    let last = set.last.flatMap { $0.isEmpty ? nil : $0 }
    let typed = isLogged(ref) ? nil : set.entered.flatMap { $0.isEmpty ? nil : $0 }
    guard suggested != nil || last != nil || typed != nil else { return nil }
    let picked: StartSource =
      last == nil ? .suggested
      : suggested == nil ? .last
      : pickedSource(ref.exerciseKey)
    let aside = typed != nil && enteredAside.contains(ref)
    return StartChoice(
      suggested: suggested, last: last, picked: picked,
      entered: aside ? nil : typed, enteredAside: aside)
  }

  /// One tap on a line of the set screen: the sets of this exercise start
  /// from [source]. Returns the event that tells the phone, or `nil` when
  /// nothing changed.
  public mutating func chooseStart(_ source: StartSource, now: Date) -> WatchEvent? {
    guard phase == .set, let key = cursor?.exerciseKey, let choice = startChoice,
      choice.offersBoth, choice.picked != source
    else { return nil }
    switch source {
    case .last: lastTimeKeys.insert(key)
    case .suggested: lastTimeKeys.remove(key)
    }
    draft = nil
    return .startChosen(view.id, key: key, source: source, at: now)
  }

  /// Takes the phone's word on what each exercise starts from, where it
  /// changed since [old]: a pick made on the phone, or the phone's echo of
  /// one made here. Unchanged, the watch's own pick stands.
  mutating func followPhoneStarts(from old: WorkoutView) {
    for exercise in view.exercises {
      guard let start = exercise.startSource else { continue }
      let before = old.exercises.first { $0.key == exercise.key }?.startSource
      guard start != before else { continue }
      switch start {
      case .last: lastTimeKeys.insert(exercise.key)
      case .suggested: lastTimeKeys.remove(exercise.key)
      }
    }
  }

  // MARK: The finish step

  /// The wheels for the set on screen; `nil` without one.
  public var finishWheels: FinishWheels? {
    guard let exercise = currentExercise, let set = currentSet, let values = shownValues
    else { return nil }
    var wheels = FinishWheels()
    if ["weight", "choice", "text"].contains(set.kind), !set.isTimed {
      let start = values.reps ?? set.repsMax ?? 0
      wheels.reps = Array(0...max(30, start + 20))
    }
    if set.kind == "weight", !exercise.crownWeights.isEmpty {
      var weights = exercise.crownWeights
      // An older phone's list may miss the starting weight: it is added
      // as it is, never computed.
      let start = values.weight ?? 0
      if !weights.contains(where: { abs($0 - start) < 0.001 }) {
        weights.append(start)
        weights.sort()
      }
      wheels.weights = weights
    }
    if set.kind == "choice", !exercise.choices.isEmpty {
      wheels.choices = exercise.choices.map(\.label)
    }
    return wheels.isEmpty ? nil : wheels
  }

  /// Done on the set screen. A set with wheels opens the finish step,
  /// preset to what the screen showed, the reps wheel in focus; any other
  /// (a set by time, by distance) is logged at once. Returns the event of
  /// a set logged.
  public mutating func finish(now: Date) -> WatchEvent? {
    guard phase == .set, let wheels = finishWheels, let values = shownValues else {
      return done(now: now)
    }
    draft = values
    focus = wheels.reps != nil ? .reps : .weight
    phase = .finish
    return nil
  }

  /// Which wheel the Digital Crown turns.
  public mutating func focusWheel(_ target: CrownFocus) {
    guard phase == .finish else { return }
    focus = target
  }

  /// The reps wheel stopped on [reps].
  public mutating func pickReps(_ reps: Int) {
    guard phase == .finish, var values = draft else { return }
    values.reps = max(0, reps)
    draft = values
  }

  /// The weight wheel stopped on [kg], one of `finishWheels.weights`; 0
  /// is no added weight.
  public mutating func pickWeight(_ kg: Double) {
    guard phase == .finish, var values = draft else { return }
    values.weight = kg > 0 ? kg : nil
    draft = values
  }

  /// The load wheel stopped on [label].
  public mutating func pickChoice(_ label: String) {
    guard phase == .finish, var values = draft else { return }
    values.weightText = label
    draft = values
  }

  /// Back from the finish step to the set, nothing logged.
  public mutating func cancelFinish() {
    guard phase == .finish else { return }
    phase = .set
    draft = nil
    focus = .none
  }
}

extension ExerciseView {
  /// The `start` the phone sent, when it is one this watch knows.
  public var startSource: StartSource? { start.flatMap(StartSource.init(rawValue:)) }
}
