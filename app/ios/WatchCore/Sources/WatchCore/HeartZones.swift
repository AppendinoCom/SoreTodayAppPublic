import Foundation

/// Five heart-rate zones; the phone computes them and sends the four
/// boundaries (docs/WATCH_APP.md §4, `zones` in the protocol).
public struct HeartZones: Equatable, Codable {
  /// The lowest bpm of zones 2 to 5, rising.
  public var lowers: [Int]

  public init(lowers: [Int]) {
    self.lowers = lowers
  }

  /// Zone 1 to 5 of [bpm]; below zone 1 counts as zone 1.
  public func zone(of bpm: Int) -> Int {
    1 + lowers.filter { bpm >= $0 }.count
  }

  /// The bpm range of [zone]: zone 1 has no low, zone 5 no high.
  public func range(of zone: Int) -> (low: Int?, high: Int?) {
    (zone <= 1 ? nil : lowers[zone - 2], zone >= 5 ? nil : lowers[zone - 1])
  }

  /// `133–146 bpm`, `<133 bpm`, `172+ bpm`.
  public func label(of zone: Int) -> String {
    switch range(of: zone) {
    case (nil, let high?): return Words.now.bpmBelow(bpm: "\(high)")
    case (let low?, nil): return Words.now.bpmAbove(bpm: "\(low)")
    case (let low?, let high?): return Words.now.bpm(bpm: "\(low)–\(high - 1)")
    default: return ""
    }
  }

  /// How far through its zone [bpm] is, 0 at the low end to 1 at the
  /// high end. Zone 1 and 5 are taken as wide as zone 2 and zone 4 (the
  /// same rule as the phone's `zonePositionOf`).
  public func position(of bpm: Int) -> Double {
    let zone = zone(of: bpm)
    let l = lowers
    let (low, high): (Int, Int)
    switch zone {
    case 1: (low, high) = (l[0] - (l[1] - l[0]), l[0])
    case 5: (low, high) = (l[3], l[3] + (l[3] - l[2]))
    default: (low, high) = (l[zone - 2], l[zone - 1])
    }
    guard high > low else { return 0 }
    return min(1, max(0, Double(bpm - low) / Double(high - low)))
  }

  /// The zone colours, the same on the phone (`#RRGGBB`), zone 1 first.
  public static let colors = ["#5B8DB8", "#3CC57E", "#E8B429", "#F07C2E", "#FF4F8B"]
}
