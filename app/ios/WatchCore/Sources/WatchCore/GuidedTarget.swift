import Foundation

/// Where the heart rate is against a guided segment's range.
public enum RangePosition: Equatable {
  case below, inside, above
}

/// The target of a guided segment as the watch shows it: the range in
/// bpm from the lifter's zones (`118–135 bpm`), or the talk test in words
/// without zones, and where the heart rate is against it. The same rules
/// as the phone's `targetRangeOf`: a zone's top is the next zone's lower
/// bound less one.
public struct GuidedTarget: Equatable {
  public var span: ClosedRange<Int>
  /// Lowest and highest bpm in range; `nil` at zone 1's low and zone 5's
  /// high end, and both `nil` without zones.
  public var low: Int?
  public var high: Int?
  public var hasZones: Bool

  public init(span: ClosedRange<Int>, zones: HeartZones?) {
    self.span = span
    hasZones = zones != nil
    guard let zones else { return }
    low = zones.range(of: span.lowerBound).low
    high = zones.range(of: span.upperBound).high.map { $0 - 1 }
  }

  /// The target of [segment] when it belongs to a guided session.
  public init?(segment: CardioSegmentPlan?, zones: HeartZones?) {
    guard let segment, segment.guide != nil, let span = segment.zoneSpan else { return nil }
    self.init(span: span, zones: zones)
  }

  /// `118–135 bpm`, `Up to 135 bpm`, `154 bpm and up`, or in words.
  public var label: String {
    guard hasZones else { return Self.talk(span.upperBound) }
    switch (low, high) {
    case (let low?, let high?): return Words.now.bpm(bpm: "\(low)–\(high)")
    case (nil, let high?): return Words.now.bpmUpTo(bpm: "\(high)")
    case (let low?, nil): return Words.now.bpmFrom(bpm: "\(low)")
    default: return Self.talk(span.upperBound)
    }
  }

  /// Where [bpm] is; `nil` without a reading or without zones.
  public func position(of bpm: Int?) -> RangePosition? {
    guard hasZones, let bpm else { return nil }
    if let low, bpm < low { return .below }
    if let high, bpm > high { return .above }
    return .inside
  }

  /// The talk test for the top zone of a range.
  public static func talk(_ zone: Int) -> String {
    switch zone {
    case ...2: return Words.now.talkFull
    case 3: return Words.now.talkShort
    case 4: return Words.now.talkFew
    default: return Words.now.talkNone
    }
  }
}

extension CardioFlow {
  /// The current segment's guided target; `nil` when it is not guided.
  public var guidedTarget: GuidedTarget? { GuidedTarget(segment: current, zones: zones) }
}
