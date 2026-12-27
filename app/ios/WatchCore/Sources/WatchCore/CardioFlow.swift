import Foundation

/// One segment of a cardio session as the watch runs it (W12).
public struct CardioSegmentPlan: Equatable {
  public var ref: SetRef
  /// `warmup`, `steady`, `work`, `recovery` or `cooldown`.
  public var kind: String
  public var seconds: Int?
  public var meters: Double?
  /// The target zone 1–5, if the plan gives an effort.
  public var zone: Int?
  /// Seconds per km, faster end first.
  public var paceFrom: Double?
  public var paceTo: Double?
  /// Set on a free session's segment (`none`, `time`, `distance`): it
  /// never ends by itself; its time or distance is a goal to reach.
  public var goal: String?
  /// The top zone of a target range of zones (`zone` to it).
  public var zoneTo: Int?
  /// Set on every segment of a guided session: what it is for.
  public var guide: String?
  /// On a part of an interval set: its round, of [rounds].
  public var round: Int?
  public var rounds: Int?

  public init(
    ref: SetRef, kind: String, seconds: Int? = nil, meters: Double? = nil, zone: Int? = nil,
    paceFrom: Double? = nil, paceTo: Double? = nil, goal: String? = nil,
    zoneTo: Int? = nil, guide: String? = nil, round: Int? = nil, rounds: Int? = nil
  ) {
    self.ref = ref
    self.kind = kind
    self.seconds = seconds
    self.meters = meters
    self.zone = zone
    self.paceFrom = paceFrom
    self.paceTo = paceTo
    self.goal = goal
    self.zoneTo = zoneTo
    self.guide = guide
    self.round = round
    self.rounds = rounds
  }

  /// The zones to stay in: `zone` up to `zoneTo`, never below `zone`.
  public var zoneSpan: ClosedRange<Int>? {
    guard let zone else { return nil }
    return zone...min(5, max(zone, zoneTo ?? zone))
  }

  /// A goal to reach rather than a segment to end.
  public var isGoal: Bool { goal != nil }

  /// Ends by itself when its time is up; a distance-only segment ends on
  /// Next segment, and so does a goal.
  public var isTimed: Bool { seconds != nil && !isGoal }

  /// `Run`, `Walk`, `Warm-up`…: what the segment card says.
  public var title: String {
    switch kind {
    case "warmup": return Words.now.phaseWarmup
    case "work": return Words.now.phaseWork
    case "recovery": return Words.now.phaseRest
    case "cooldown": return Words.now.phaseCooldown
    default: return Words.now.phaseSteady
    }
  }
}

/// What the screen should do after an update.
public enum CardioCue: Equatable {
  /// A new segment began: the phase pattern ([PhaseHaptics.change]) and
  /// the full-screen phase card.
  case segmentStarted(index: Int)
  /// A second of the countdown to the next segment (3, 2, 1) of a timed
  /// one; the last segment has none, it ends the session.
  case segmentEnding(secondsLeft: Int)
  /// Heart rate 20 s out of the target zone (W12·a).
  case outOfZone(above: Bool, zone: Int)
  /// The last segment ended.
  case finished
  /// A free session reached its goal; it goes on until the lifter ends it.
  case goalReached
  /// The phone paused or resumed the session (the watch's Health session
  /// follows).
  case pauseChanged(paused: Bool)
}

/// What a finished segment came to.
public struct SegmentResult: Equatable {
  public var ref: SetRef
  public var seconds: Int
  public var meters: Double?
  public var heartRate: Int?
  public var zoneSeconds: [Int]
}

/// A cardio session with segments, pure: time, heart rate and distance
/// are passed in; cues and finished segments come out.
public struct CardioFlow: Equatable {
  public private(set) var segments: [CardioSegmentPlan]
  public private(set) var index = 0
  public internal(set) var startedAt: Date
  public internal(set) var segmentStartedAt: Date
  public private(set) var segmentStartMeters: Double = 0
  public internal(set) var pausedAt: Date?
  /// Paused time in the current segment.
  public internal(set) var segmentPaused: TimeInterval = 0
  public internal(set) var totalPaused: TimeInterval = 0
  public private(set) var zones: HeartZones?
  /// Seconds in each zone, the whole session and the current segment.
  public private(set) var zoneSeconds = [0, 0, 0, 0, 0]
  public private(set) var segmentZoneSeconds = [0, 0, 0, 0, 0]
  public private(set) var heartRate: Int?
  public private(set) var maxHeartRate: Int?
  public private(set) var meters: Double = 0
  public private(set) var results: [SegmentResult] = []
  public var alertsOn = true
  /// Whether the goal of the current segment was reached already.
  public private(set) var goalReached = false
  /// When the lifter last started, paused, resumed, moved on or ended the
  /// session here or on the phone: an older clock from the phone is out
  /// of date (protocol `clock`).
  public internal(set) var lastChange: Date?
  /// How many of the phone's segments come before the watch's first (done
  /// before the watch joined): the phone's number of segment `index`.
  public internal(set) var phoneOffset = 0

  var lastTick: Date
  private var heartSum = 0.0
  private var heartTime = 0.0
  private var segmentHeartSum = 0.0
  private var segmentHeartTime = 0.0
  private var outsideSince: Date?
  private var lastAlert: Date?
  /// The countdown second cued last in this segment.
  private var countedDown: Int?
  /// Where the phone's clock has the current segment begin, once heard.
  private var phoneStart: Int?
  /// What the segment had measured before the phone started it over.
  private var setAside: SetAside?

  private struct SetAside: Equatable {
    var phoneStart: Int
    var startMeters: Double
    var zoneSeconds: [Int]
    var heartSum: Double
    var heartTime: Double
  }

  public init(segments: [CardioSegmentPlan], zones: HeartZones?, now: Date) {
    self.segments = segments
    self.zones = zones
    startedAt = now
    segmentStartedAt = now
    lastTick = now
    lastChange = now
  }

  public var current: CardioSegmentPlan? { index < segments.count ? segments[index] : nil }
  public var isFinished: Bool { index >= segments.count }
  public var isPaused: Bool { pausedAt != nil }

  /// Active time of the whole session.
  public func elapsed(at now: Date) -> TimeInterval {
    (pausedAt ?? now).timeIntervalSince(startedAt) - totalPaused
  }

  /// Active time of the current segment.
  public func segmentElapsed(at now: Date) -> TimeInterval {
    (pausedAt ?? now).timeIntervalSince(segmentStartedAt) - segmentPaused
  }

  /// Seconds left of a timed segment; `nil` for a distance one, and for a
  /// goal once reached (the screen then shows the time so far).
  public func timeLeft(at now: Date) -> Int? {
    guard let seconds = current?.seconds else { return nil }
    let left = seconds - Int(segmentElapsed(at: now))
    if current?.isGoal == true, left <= 0 { return nil }
    return max(0, left)
  }

  /// Metres left of a distance segment; `nil` for a goal once reached.
  public var metersLeft: Double? {
    guard let target = current?.meters, current?.seconds == nil else { return nil }
    let left = target - (meters - segmentStartMeters)
    if current?.isGoal == true, left <= 0 { return nil }
    return max(0, left)
  }

  /// Whether the current segment's goal is reached by [now].
  private func reachesGoal(at now: Date) -> Bool {
    guard let segment = current, segment.isGoal else { return false }
    if let seconds = segment.seconds { return Int(segmentElapsed(at: now)) >= seconds }
    if let target = segment.meters { return meters - segmentStartMeters >= target }
    return false
  }

  public var currentZone: Int? { heartRate.flatMap { bpm in zones?.zone(of: bpm) } }

  /// Average heart rate of the session, time-weighted.
  public var averageHeartRate: Int? {
    heartTime > 0 ? Int((heartSum / heartTime).rounded()) : nil
  }

  // MARK: Updates

  /// A new reading or a clock tick: counts time in zones, ends a timed
  /// segment whose time is up and watches the target zone.
  public mutating func update(now: Date, heartRate bpm: Int? = nil, meters total: Double? = nil)
    -> [CardioCue]
  {
    // The time since the last update counts at the reading held until now.
    if !isPaused, !isFinished { count(until: now) }
    if let bpm { heartRate = bpm }
    if let total { meters = max(meters, total) }
    guard !isPaused, !isFinished else { return [] }
    var cues: [CardioCue] = []
    if let alert = zoneAlert(now: now) { cues.append(alert) }
    if current?.isGoal == true {
      if !goalReached, reachesGoal(at: now) {
        goalReached = true
        cues.append(.goalReached)
      }
      return cues
    }
    if let left = timeLeft(at: now), left <= 0 { return cues + advance(now: now) }
    if let ending = countdown(at: now) { cues.append(ending) }
    return cues
  }

  /// Next segment (a tap, or a distance segment done).
  public mutating func next(now: Date) -> [CardioCue] {
    guard !isFinished else { return [] }
    lastChange = now
    count(until: now)
    return advance(now: now)
  }

  /// Ends the session now: the current segment counts as done. A paused
  /// session ends where it was paused.
  public mutating func end(now: Date) {
    lastChange = now
    let at = pausedAt ?? now
    count(until: at)
    while !isFinished { _ = advance(now: at) }
    pausedAt = nil
  }

  public mutating func pause(now: Date) {
    guard !isPaused else { return }
    lastChange = now
    count(until: now)
    pausedAt = now
  }

  public mutating func resume(now: Date) {
    guard let pausedAt else { return }
    lastChange = now
    let gap = now.timeIntervalSince(pausedAt)
    totalPaused += gap
    segmentPaused += gap
    self.pausedAt = nil
    lastTick = now
  }

  /// The phone's number of the current segment.
  public var phoneIndex: Int { index + phoneOffset }

  /// Seconds so far in the zone the heart rate is in now.
  public var secondsInCurrentZone: Int? { currentZone.map { zoneSeconds[$0 - 1] } }

  // MARK: Inside

  mutating func count(until now: Date) {
    let step = now.timeIntervalSince(lastTick)
    lastTick = now
    guard step > 0, step <= 120, let bpm = heartRate else { return }
    heartSum += Double(bpm) * step
    heartTime += step
    segmentHeartSum += Double(bpm) * step
    segmentHeartTime += step
    maxHeartRate = max(maxHeartRate ?? 0, bpm)
    if let zone = zones?.zone(of: bpm) {
      let whole = Int(step.rounded())
      zoneSeconds[zone - 1] += whole
      segmentZoneSeconds[zone - 1] += whole
    }
  }

  /// The phone has the current segment begin at [start] running seconds.
  /// Later than before: it was started over there, so what it measured
  /// here no longer counts; back again (Undo there), it does.
  mutating func follow(phoneStart start: Int, now: Date) {
    let known = phoneStart
    phoneStart = start
    guard let known, start != known, !isFinished else { return }
    if !isPaused { count(until: now) }
    if start > known {
      setAside = SetAside(
        phoneStart: known, startMeters: segmentStartMeters, zoneSeconds: segmentZoneSeconds,
        heartSum: segmentHeartSum, heartTime: segmentHeartTime)
      beginMeasuring()
    } else if let before = setAside, before.phoneStart == start {
      segmentStartMeters = before.startMeters
      segmentZoneSeconds = zip(segmentZoneSeconds, before.zoneSeconds).map { $0 + $1 }
      segmentHeartSum += before.heartSum
      segmentHeartTime += before.heartTime
      setAside = nil
    }
  }

  /// The current segment has measured nothing yet.
  private mutating func beginMeasuring() {
    goalReached = false
    segmentStartMeters = meters
    segmentZoneSeconds = [0, 0, 0, 0, 0]
    segmentHeartSum = 0
    segmentHeartTime = 0
    outsideSince = nil
    countedDown = nil
  }

  mutating func advance(now: Date) -> [CardioCue] {
    guard let segment = current else { return [] }
    let moved = meters - segmentStartMeters
    results.append(
      SegmentResult(
        ref: segment.ref,
        seconds: max(1, Int(segmentElapsed(at: now).rounded())),
        meters: moved > 0 ? moved : nil,
        heartRate: segmentHeartTime > 0 ? Int((segmentHeartSum / segmentHeartTime).rounded()) : nil,
        zoneSeconds: segmentZoneSeconds))
    index += 1
    segmentStartedAt = now
    segmentPaused = 0
    phoneStart = nil
    setAside = nil
    beginMeasuring()
    return isFinished ? [.finished] : [.segmentStarted(index: index)]
  }

  /// The countdown cue of the second [now] is in, once each, in the last
  /// [PhaseHaptics.countdownSeconds] of a timed segment with one after it.
  private mutating func countdown(at now: Date) -> CardioCue? {
    guard index + 1 < segments.count, let left = timeLeft(at: now),
      left > 0, left <= PhaseHaptics.countdownSeconds, countedDown != left
    else { return nil }
    countedDown = left
    return .segmentEnding(secondsLeft: left)
  }

  /// W12·a: 20 s out of the target zones, at most once a minute, never in
  /// a segment's first minute (the phone's `RangeWatch` keeps the same).
  private mutating func zoneAlert(now: Date) -> CardioCue? {
    guard alertsOn, let span = current?.zoneSpan, let zone = currentZone,
      segmentElapsed(at: now) >= 60
    else {
      outsideSince = nil
      return nil
    }
    let target = zone > span.upperBound ? span.upperBound : span.lowerBound
    guard !span.contains(zone) else {
      outsideSince = nil
      return nil
    }
    let since = outsideSince ?? now
    outsideSince = since
    guard now.timeIntervalSince(since) >= 20 else { return nil }
    if let lastAlert, now.timeIntervalSince(lastAlert) < 60 { return nil }
    lastAlert = now
    return .outOfZone(above: zone > target, zone: target)
  }
}
