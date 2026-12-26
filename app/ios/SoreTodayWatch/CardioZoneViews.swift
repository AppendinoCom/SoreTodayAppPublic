import SwiftUI

/// The five heart-rate zones as blocks, the phone's live view scaled
/// down: the current zone wide, tall and bright with its name, the other
/// four short and dimmed in their own colours, and a pointer in the
/// zone's colour under the row at the heart rate's place in its zone.
struct ZoneBlocks: View {
  let zones: HeartZones
  let bpm: Int?
  var height: CGFloat = 28

  private let gap: CGFloat = 3
  private let wide: CGFloat = 4
  private let pointer: CGFloat = 7

  var body: some View {
    let zone = bpm.map(zones.zone(of:))
    GeometryReader { geometry in
      let unit = (geometry.size.width - gap * 4) / (zone == nil ? 5 : 4 + wide)
      ZStack(alignment: .topLeading) {
        HStack(alignment: .center, spacing: gap) {
          ForEach(1...5, id: \.self) { z in
            block(z, current: z == zone, unit: unit)
          }
        }
        .frame(height: height)
        if let zone, let bpm {
          let place = min(max(CGFloat(zones.position(of: bpm)), 0.05), 0.95)
          let x = CGFloat(zone - 1) * (unit + gap) + place * unit * wide
          Image(systemName: "arrowtriangle.up.fill")
            .font(.system(size: pointer + 2))
            .foregroundStyle(Theme.zoneColor(zone))
            .offset(x: x - (pointer + 2) / 2, y: height + 1)
        }
      }
      .animation(.easeOut(duration: 0.3), value: zone)
    }
    .frame(height: height + pointer + 4)
  }

  private func block(_ z: Int, current: Bool, unit: CGFloat) -> some View {
    RoundedRectangle(cornerRadius: current ? 7 : 4, style: .continuous)
      .fill(Theme.zoneColor(z).opacity(current ? 1 : 0.35))
      .frame(width: current ? unit * wide : unit, height: current ? height : height * 0.42)
      .overlay {
        if current {
          Text(Words.now.upper(Words.now.zone(zone: "\(z)")))
            .font(.system(size: 13, weight: .heavy, design: .rounded))
            .tracking(0.6)
            .foregroundStyle(.white)
            .minimumScaleFactor(0.6)
            .lineLimit(1)
        }
      }
  }
}

/// A figure over its label: `Time in zone`, `Elapsed`.
struct WatchStat: View {
  let value: String
  let label: String
  var color: Color = .primary
  var alignment: HorizontalAlignment = .leading

  var body: some View {
    VStack(alignment: alignment, spacing: 0) {
      Text(value)
        .font(.system(size: 19, weight: .bold, design: .rounded).monospacedDigit())
        .foregroundStyle(color)
        .minimumScaleFactor(0.7)
        .lineLimit(1)
      Text(label).font(.system(size: 11)).foregroundStyle(.secondary)
    }
  }
}

/// A guided segment's target under the heart rate: the part and the time
/// left in it, the range to stay in, green inside and amber outside.
struct GuidedTargetLine: View {
  let target: GuidedTarget
  let bpm: Int?
  let title: String
  let left: Int?

  var body: some View {
    let position = target.position(of: bpm)
    let color: Color = switch position {
    case .inside: Theme.green
    case .below, .above: Theme.amber
    case nil: .secondary
    }
    VStack(alignment: .leading, spacing: 0) {
      HStack {
        Text(title).fontWeight(.semibold)
        Spacer()
        if let left { Text(Display.clock(left)).monospacedDigit() }
      }
      .font(.caption2)
      .foregroundStyle(.secondary)
      Text(target.label)
        .font(.footnote.weight(.semibold))
        .lineLimit(2)
        .minimumScaleFactor(0.8)
      if let status = Self.status(position) {
        Text(status).font(.caption2.weight(.semibold)).foregroundStyle(color)
      }
    }
  }

  static func status(_ position: RangePosition?) -> String? {
    switch position {
    case .inside: return Words.now.inRange
    case .below: return Words.now.below
    case .above: return Words.now.above
    case nil: return nil
    }
  }
}
