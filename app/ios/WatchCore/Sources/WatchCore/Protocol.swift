import Foundation

/// The version of docs/watch/protocol.md this watch speaks.
public let watchProtocolVersion = 1

/// What the phone sends: the workout in progress, or what Start offers.
public struct PhoneState: Decodable, Equatable {
  public var v: Int
  public var workout: WorkoutView?
  public var today: TodayView?
  /// Today's program day laid out whole, `id` empty: what the watch
  /// starts alone with no phone in reach (W15).
  public var preview: WorkoutView?
  /// The workout finished last on the phone: a workout of the watch's that
  /// is gone with this id was finished; with another, it was thrown away.
  public var finishedId: String?
  /// Grows with every state; an older one than the last taken is stale.
  /// Int64: an Apple Watch's `Int` is 32 bits.
  public var rev: Int64?
  /// The language the phone app is shown in (`de`); an older phone sends
  /// none.
  public var language: String?

  public init(
    v: Int = watchProtocolVersion, workout: WorkoutView? = nil, today: TodayView? = nil,
    preview: WorkoutView? = nil, finishedId: String? = nil, rev: Int64? = nil,
    language: String? = nil
  ) {
    self.v = v
    self.workout = workout
    self.today = today
    self.preview = preview
    self.finishedId = finishedId
    self.rev = rev
    self.language = language
  }

  /// The state in [json]; `nil` for another major version or bad JSON.
  public static func decode(_ json: String) -> PhoneState? {
    guard let data = json.data(using: .utf8),
      let state = try? WireDates.decoder.decode(PhoneState.self, from: data),
      state.v == watchProtocolVersion
    else { return nil }
    return state
  }
}

/// A program day: `{program, cycle, week, day}`.
public struct DayRef: Codable, Equatable {
  public var program: String
  public var cycle: Int
  public var week: Int
  public var day: String

  public init(program: String, cycle: Int, week: Int, day: String) {
    self.program = program
    self.cycle = cycle
    self.week = week
    self.day = day
  }
}

/// The program day the phone's Today screen would start.
public struct TodayView: Decodable, Equatable {
  public var name: String
  public var exerciseCount: Int
  public var week: Int?
}

public struct WorkoutView: Decodable, Equatable {
  public var id: String
  public var name: String
  public var week: Int?
  public var startedAt: Date
  public var finished: Bool
  public var unit: String
  public var perKg: Double
  public var exercises: [ExerciseView]
  public var current: SetRef?
  /// The lowest bpm of heart-rate zones 2 to 5.
  public var zones: [Int]?
  /// `false` when the lifter turned the out-of-zone alerts off.
  public var zoneAlerts: Bool?
  /// `false` when a change of phase should not play its pattern here, or
  /// not show its full-screen card ([phaseCues]).
  public var phaseHaptics: Bool?
  public var phaseCues: Bool?
  /// `"watch"` when the watch's own sensor comes before a forwarded strap.
  public var heartPrimary: String?
  /// The program day a preview is made from.
  public var day: DayRef?
  /// Ids of workouts the watch started alone that were merged into this.
  public var aliases: [String]?
  /// When the rest running on the phone ends, however it was started
  /// there; absent while none runs (and from an older phone).
  public var restEndsAt: Date?
  /// What the phone counts of the workout so far (the stats page);
  /// absent from an older phone.
  public var stats: StatsView?
  /// Seconds of the workout's pauses that ended, and the start of the
  /// pause going on; both absent from an older phone and while none was.
  public var pausedSeconds: Int?
  public var pausedAt: Date?

  public var heartZones: HeartZones? {
    zones.flatMap { $0.count == 4 ? HeartZones(lowers: $0) : nil }
  }

  /// Paused on the phone: the clock stands still until it goes on.
  public var isPaused: Bool { pausedAt != nil && !finished }

  /// The workout's time at [date] without its pauses: it stops at the
  /// start of a pause going on, and is never negative
  /// (docs/adr/0006-workout-pause.md).
  public func elapsedSeconds(at date: Date) -> Int {
    let end = isPaused ? min(date, pausedAt!) : date
    let seconds = end.timeIntervalSince(startedAt) - Double(pausedSeconds ?? 0)
    return max(0, Int(seconds))
  }
}

public struct ExerciseView: Decodable, Equatable {
  public var key: String
  public var name: String
  public var skipped: Bool
  /// Completed early on the phone or here: its open sets are not done.
  var completedFlag: Bool?
  public var sets: [SetView]
  /// The weight wheel's weights (W3·f), kilograms, lightest first, from
  /// the grid of the phone's tips; empty: no weight wheel.
  public var crownWeights: [Double]
  /// What the sets start from where picked (`StartSource`); absent from
  /// an older phone and where nothing was picked.
  public var start: String?
  /// The plan's superset (`A`, `B`…), if any.
  public var superset: String?
  /// The plan's note, read-only.
  public var note: String?
  /// The lifter's own note the phone's card shows (the first one).
  public var ownNote: String?
  /// The plan's working sets in one line (the detail page).
  public var plan: PlanView?
  var choiceList: [ChoiceView]?
  var substituteList: [SubstituteView]?
  /// Set for a cardio exercise: the watch runs it as a session (W12).
  public var cardio: CardioView?

  /// Completed early (`"completed": true`); absent from older phones.
  public var completed: Bool { completedFlag ?? false }
  /// Nothing more is asked of it: skipped or completed early.
  public var isClosed: Bool { skipped || completed }

  /// A load list in order, easier to harder (W6); empty without one.
  public var choices: [ChoiceView] { choiceList ?? [] }
  /// What can stand in for the exercise, best first (W10).
  public var substitutes: [SubstituteView] { substituteList ?? [] }

  enum CodingKeys: String, CodingKey {
    case key, name, skipped, sets, crownWeights, start, superset, note, cardio, ownNote, plan
    case completedFlag = "completed"
    case choiceList = "choices"
    case substituteList = "substitutes"
  }
}

/// The workout so far as the phone counts it: working sets only, never
/// warm-ups (docs/watch/protocol.md, `stats`).
public struct StatsView: Decodable, Equatable {
  /// Kilograms × reps of the working sets logged.
  public var volumeKg: Double
  public var setsDone: Int
  /// Done plus the working sets still open in exercises not passed on.
  public var setsTotal: Int

  public init(volumeKg: Double, setsDone: Int, setsTotal: Int) {
    self.volumeKg = volumeKg
    self.setsDone = setsDone
    self.setsTotal = setsTotal
  }
}

/// The plan of an exercise's working sets: `3 × 8–10 · RIR 2`. RIR only
/// where the plan sets it, never from warm-ups.
public struct PlanView: Decodable, Equatable {
  public var sets: Int
  public var repsMin: Int?
  public var repsMax: Int?
  /// A count the plan names in words (`AMRAP`).
  public var repsText: String?
  public var seconds: Int?
  /// The lowest RIR of the working sets and, when it differs, the highest.
  public var rir: Double?
  public var rirMax: Double?

  public init(
    sets: Int, repsMin: Int? = nil, repsMax: Int? = nil, repsText: String? = nil,
    seconds: Int? = nil, rir: Double? = nil, rirMax: Double? = nil
  ) {
    self.sets = sets
    self.repsMin = repsMin
    self.repsMax = repsMax
    self.repsText = repsText
    self.seconds = seconds
    self.rir = rir
    self.rirMax = rirMax
  }
}

/// How the watch runs a cardio exercise: the Health activity and place.
public struct CardioView: Decodable, Equatable {
  /// `run`, `treadmill`, `swim`, `bike`…
  public var modality: String
  /// `running`, `walking`, `cycling`, `hiit`, `rowing`, `elliptical`,
  /// `stairs`, `mixedCardio`, `swimming`, `hiking`, `other`.
  public var activity: String
  /// `indoor`, `outdoor` or `ask`.
  public var location: String
  public var poolLength: Int?
  public var asksEffort: Bool?
  /// The session's clock once started on the phone or the watch.
  public var clock: CardioClock?

  public init(
    modality: String, activity: String, location: String, poolLength: Int? = nil,
    clock: CardioClock? = nil
  ) {
    self.modality = modality
    self.activity = activity
    self.location = location
    self.poolLength = poolLength
    self.clock = clock
  }
}

/// The cardio target of a set (a segment).
public struct SegmentView: Decodable, Equatable {
  public var kind: String
  public var zone: Int?
  /// Seconds per km, faster end first.
  public var pace: [Double]?
  /// `none`, `time` or `distance` on the one segment of a session started
  /// freely: its time or distance is a goal, not an end.
  public var goal: String?
  /// The top zone of a range of zones (`zone` to it), on a guided session.
  public var zoneTo: Int?
  /// What a guided session is for: `fatBurn`, `endurance`, `tempo`,
  /// `intervals`.
  public var guide: String?
  /// On a part of an interval set: its round (1-based), of `rounds`.
  public var round: Int?
  public var rounds: Int?

  public init(
    kind: String, zone: Int? = nil, pace: [Double]? = nil, goal: String? = nil,
    zoneTo: Int? = nil, guide: String? = nil, round: Int? = nil, rounds: Int? = nil
  ) {
    self.kind = kind
    self.zone = zone
    self.pace = pace
    self.goal = goal
    self.zoneTo = zoneTo
    self.guide = guide
    self.round = round
    self.rounds = rounds
  }
}

public struct ChoiceView: Decodable, Equatable {
  public var label: String
  /// `#RRGGBB`, if the value has a colour.
  public var color: String?
}

public struct SubstituteView: Decodable, Equatable, Identifiable {
  public var id: String
  public var name: String
  public var reason: String
}

public struct SetView: Decodable, Equatable {
  public var type: String
  public var index: Int
  /// `weight`, `text`, `choice`, `time`, `distance` or `other` (see the
  /// protocol).
  public var kind: String
  public var suggested: SetValues
  public var last: SetValues?
  public var logged: SetValues?
  /// Typed into the phone's row of this set and not ticked yet (only the
  /// fields typed); absent from an older phone. The set starts from it.
  public var entered: SetValues?
  public var repsMin: Int?
  public var repsMax: Int?
  public var rir: Double?
  public var rest: Int?
  public var segment: SegmentView?

  public var isWarmup: Bool { type == "warmup" }
  /// The weight and reps can be changed with the Crown.
  public var isEditable: Bool { kind == "weight" || kind == "choice" }
  /// Logged by time: Start counts up, Done stops (W6).
  public var isTimed: Bool { kind == "time" }
}

/// Values of a set. Weights in kilograms.
public struct SetValues: Codable, Equatable {
  public var weight: Double?
  public var weightText: String?
  public var reps: Int?
  public var seconds: Int?
  public var meters: Double?
  public var rir: Double?
  /// Cardio: average and highest heart rate, seconds in zones 1–5, effort.
  public var hr: Int?
  public var hrMax: Int?
  public var zones: [Int]?
  public var effort: Int?

  public init(
    weight: Double? = nil, weightText: String? = nil, reps: Int? = nil,
    seconds: Int? = nil, meters: Double? = nil, rir: Double? = nil
  ) {
    self.weight = weight
    self.weightText = weightText
    self.reps = reps
    self.seconds = seconds
    self.meters = meters
    self.rir = rir
  }

  public var isEmpty: Bool {
    weight == nil && weightText == nil && reps == nil && seconds == nil && meters == nil
  }
}

/// A set of an exercise: the exercise's key, the kind of set, its index.
public struct SetRef: Codable, Hashable {
  public var exerciseKey: String
  public var setType: String
  public var index: Int

  public init(exerciseKey: String, setType: String, index: Int) {
    self.exerciseKey = exerciseKey
    self.setType = setType
    self.index = index
  }
}

/// ISO 8601 dates as the phone writes them, with or without fractions.
enum WireDates {
  static let decoder: JSONDecoder = {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .custom { decoder in
      let text = try decoder.singleValueContainer().decode(String.self)
      guard let date = parse(text) else {
        throw DecodingError.dataCorrupted(
          .init(codingPath: decoder.codingPath, debugDescription: "Bad date \(text)"))
      }
      return date
    }
    return decoder
  }()

  static func parse(_ text: String) -> Date? {
    let fractional = ISO8601DateFormatter()
    fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    return fractional.date(from: text) ?? ISO8601DateFormatter().date(from: text)
  }

  static func format(_ date: Date) -> String {
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    return formatter.string(from: date)
  }
}
