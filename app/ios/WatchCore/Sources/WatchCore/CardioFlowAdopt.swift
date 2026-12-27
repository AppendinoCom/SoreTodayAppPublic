import Foundation

/// The phone's clock taken over (protocol `clock`): the phone and the
/// watch run one session, so they show one time.
extension CardioFlow {
  /// A session the phone started (or one this watch takes up again after
  /// the app was relaunched): on the phone's clock from the start.
  public init(segments: [CardioSegmentPlan], zones: HeartZones?, joining clock: CardioClock, now: Date) {
    self.init(segments: segments, zones: zones, now: now)
    lastChange = nil
    _ = adopt(clock, now: now)
  }

  /// Follows [clock]: its start and pauses become the session's, so the
  /// elapsed time is the phone's; a segment the phone moved on to is
  /// moved on to here, one started over there starts over here; an end
  /// there ends the session here. Never goes back a segment, and leaves a
  /// clock alone that is older than the last change made here (it crossed
  /// this watch's own change on the way).
  public mutating func adopt(_ clock: CardioClock, now: Date) -> [CardioCue] {
    if let lastChange, let changed = clock.changedAt, changed < lastChange.addingTimeInterval(-1) {
      return []
    }
    if let changed = clock.changedAt { lastChange = max(lastChange ?? changed, changed) }
    phoneOffset = max(0, clock.segments - segments.count)
    var cues = adoptPause(clock, now: now)
    startedAt = clock.startedAt
    totalPaused = TimeInterval(clock.paused)
    if clock.isEnded {
      if !isFinished {
        end(now: now)
        cues.append(.finished)
      }
      return cues
    }
    let target = clock.index - phoneOffset
    var moved = false
    while index < target, !isFinished {
      if !isPaused { count(until: now) }
      _ = advance(now: now)
      moved = true
    }
    if index == target {
      follow(phoneStart: clock.segmentStart, now: now)
      alignSegment(clock, now: now)
    }
    if moved, !isFinished { cues.append(.segmentStarted(index: index)) }
    return cues
  }

  /// Pauses or resumes as the phone has it.
  private mutating func adoptPause(_ clock: CardioClock, now: Date) -> [CardioCue] {
    if let paused = clock.pausedAt {
      let wasPaused = isPaused
      if !wasPaused { count(until: now) }
      pausedAt = min(paused, now)
      return wasPaused ? [] : [.pauseChanged(paused: true)]
    }
    guard isPaused else { return [] }
    pausedAt = nil
    lastTick = now
    return [.pauseChanged(paused: false)]
  }

  /// The current segment begins where the phone has it begin.
  private mutating func alignSegment(_ clock: CardioClock, now: Date) {
    let reference = clock.pausedAt.map { min($0, now) } ?? now
    let inSegment = clock.elapsed(at: reference) - TimeInterval(clock.segmentStart)
    segmentStartedAt = reference.addingTimeInterval(-max(0, inSegment))
    segmentPaused = 0
  }
}
