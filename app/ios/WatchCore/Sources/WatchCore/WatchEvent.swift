import Foundation

/// Something that happened on the watch, for the phone to apply. Append
/// only: each has its own id and the watch's time (docs/watch/protocol.md).
public struct WatchEvent: Encodable, Equatable {
  public var v = watchProtocolVersion
  public var id: String
  public var at: String
  public var kind: String
  public var workoutId: String?
  public var exerciseKey: String?
  public var setType: String?
  public var index: Int?
  public var weight: Double?
  public var weightText: String?
  public var reps: Int?
  public var seconds: Int?
  public var meters: Double?
  public var rir: Double?
  public var healthSaved: Bool?
  public var exerciseId: String?
  public var hr: Int?
  public var hrMax: Int?
  public var zones: [Int]?
  public var effort: Int?
  public var day: DayRef?
  public var action: String?
  public var segment: Int?
  public var endsAt: String?
  public var source: String?

  init(kind: String, at: Date, id: String = UUID().uuidString.lowercased(), workoutId: String?) {
    self.kind = kind
    self.at = WireDates.format(at)
    self.id = id
    self.workoutId = workoutId
  }

  public static func setLogged(
    _ workoutId: String, _ set: SetRef, _ values: SetValues, at: Date, edited: Bool = false
  ) -> WatchEvent {
    var event = WatchEvent(kind: edited ? "setEdited" : "setLogged", at: at, workoutId: workoutId)
    event.place(set)
    event.weight = values.weight
    event.weightText = values.weightText
    event.reps = values.reps
    event.seconds = values.seconds
    event.meters = values.meters
    event.rir = values.rir
    event.hr = values.hr
    event.hrMax = values.hrMax
    event.zones = values.zones
    event.effort = values.effort
    return event
  }

  public static func setSkipped(_ workoutId: String, _ set: SetRef, at: Date) -> WatchEvent {
    var event = WatchEvent(kind: "setSkipped", at: at, workoutId: workoutId)
    event.place(set)
    return event
  }

  public static func exerciseSkipped(_ workoutId: String, key: String, at: Date) -> WatchEvent {
    var event = WatchEvent(kind: "exerciseSkipped", at: at, workoutId: workoutId)
    event.exerciseKey = key
    return event
  }

  /// The lifter picked the exercise [key] in the overview (W9): the
  /// phone opens its card, which makes it the exercise in focus.
  public static func exerciseOpened(_ workoutId: String, key: String, at: Date) -> WatchEvent {
    var event = WatchEvent(kind: "exerciseOpened", at: at, workoutId: workoutId)
    event.exerciseKey = key
    return event
  }

  /// The lifter picked what the sets of [key] start from (W3): the phone's
  /// rows of it start from the same values.
  public static func startChosen(
    _ workoutId: String, key: String, source: StartSource, at: Date
  ) -> WatchEvent {
    var event = WatchEvent(kind: "startChosen", at: at, workoutId: workoutId)
    event.exerciseKey = key
    event.source = source.rawValue
    return event
  }

  public static func exerciseCompleted(_ workoutId: String, key: String, at: Date) -> WatchEvent {
    var event = WatchEvent(kind: "exerciseCompleted", at: at, workoutId: workoutId)
    event.exerciseKey = key
    return event
  }

  public static func setAdded(_ workoutId: String, key: String, setType: String, at: Date)
    -> WatchEvent
  {
    var event = WatchEvent(kind: "setAdded", at: at, workoutId: workoutId)
    event.exerciseKey = key
    event.setType = setType
    return event
  }

  public static func exerciseSwapped(
    _ workoutId: String, key: String, to exerciseId: String, at: Date
  ) -> WatchEvent {
    var event = WatchEvent(kind: "exerciseSwapped", at: at, workoutId: workoutId)
    event.exerciseKey = key
    event.exerciseId = exerciseId
    return event
  }

  public static func sessionStarted(_ workoutId: String, at: Date) -> WatchEvent {
    WatchEvent(kind: "sessionStarted", at: at, workoutId: workoutId)
  }

  public static func workoutFinished(_ workoutId: String, healthSaved: Bool, at: Date) -> WatchEvent {
    var event = WatchEvent(kind: "workoutFinished", at: at, workoutId: workoutId)
    event.healthSaved = healthSaved
    return event
  }

  /// Discarded on the watch (End → Discard): the phone throws the
  /// workout away, as its own Discard does. Ignored for a finished one.
  public static func workoutDiscarded(_ workoutId: String, at: Date) -> WatchEvent {
    WatchEvent(kind: "workoutDiscarded", at: at, workoutId: workoutId)
  }

  /// Started on the watch alone from the preview of [day] (W15): the phone
  /// makes the workout under [workoutId] when it gets this.
  public static func workoutStarted(_ workoutId: String, day: DayRef?, at: Date) -> WatchEvent {
    var event = WatchEvent(kind: "workoutStarted", at: at, workoutId: workoutId)
    event.day = day
    return event
  }

  /// The lifter started (`start`), paused, resumed, moved on (`next`) or
  /// ended (`end`) the cardio session of [key] here; [segment] is the
  /// phone's number of the segment it was on.
  public static func cardioControl(
    _ workoutId: String, key: String, action: String, segment: Int?, at: Date
  ) -> WatchEvent {
    var event = WatchEvent(kind: "cardioControl", at: at, workoutId: workoutId)
    event.exerciseKey = key
    event.action = action
    event.segment = segment
    return event
  }

  /// The lifter changed the rest here: Skip ([endsAt] `nil`) or the
  /// Crown (it now ends at [endsAt]). The phone's rest follows.
  public static func restChanged(_ workoutId: String, endsAt: Date?, at: Date) -> WatchEvent {
    var event = WatchEvent(kind: "restChanged", at: at, workoutId: workoutId)
    event.endsAt = endsAt.map(WireDates.format)
    return event
  }

  public static func startRequested(at: Date) -> WatchEvent {
    WatchEvent(kind: "startRequested", at: at, workoutId: nil)
  }

  private mutating func place(_ set: SetRef) {
    exerciseKey = set.exerciseKey
    setType = set.setType
    index = set.index
  }

  /// The event as the JSON text that travels to the phone.
  public func json() -> String {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let data = (try? encoder.encode(self)) ?? Data()
    return String(decoding: data, as: UTF8.self)
  }
}
