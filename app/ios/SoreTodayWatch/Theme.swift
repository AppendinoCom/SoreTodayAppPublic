import SwiftUI

/// The phone's colours on the watch's black (docs/WATCH_APP.md §1.8).
enum Theme {
  static let teal = Color(red: 0x3B / 255, green: 0x8C / 255, blue: 0x8C / 255)
  static let tealText = Color(red: 0x5F / 255, green: 0xB3 / 255, blue: 0xB3 / 255)
  static let amber = Color(red: 0xD4 / 255, green: 0xA0 / 255, blue: 0x17 / 255)
  static let pink = Color(red: 0xD6 / 255, green: 0x33 / 255, blue: 0x7A / 255)
  static let green = Color(red: 0x2E / 255, green: 0x7D / 255, blue: 0x5B / 255)
  static let blue = Color(red: 0x5B / 255, green: 0x8D / 255, blue: 0xB8 / 255)

  /// Heart-rate zone 1–5 in the colours shared with the phone (§4).
  static func zoneColor(_ zone: Int) -> Color {
    Color(hex: HeartZones.colors[min(max(zone, 1), 5) - 1])
  }

  /// The band of a cardio segment (W12): warm-up amber, work teal,
  /// recovery grey, cool-down blue.
  static func segmentColor(_ kind: String?) -> Color {
    switch kind {
    case "warmup": return amber
    case "work": return teal
    case "recovery": return .gray
    case "cooldown": return blue
    default: return teal.opacity(0.7)
    }
  }

  static func number(_ size: CGFloat) -> Font {
    .system(size: size, weight: .semibold, design: .rounded).monospacedDigit()
  }
}

/// The full-width main button of a screen, at least 52 pt tall.
struct MainButton: View {
  let title: String
  var color: Color = Theme.teal
  /// With the wrist down (always-on, W13): an outline, no fill.
  var outlined = false
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      Text(title).font(.headline).frame(maxWidth: .infinity, minHeight: labelHeight)
    }
    .buttonStyle(.borderedProminent)
    .modifier(FullWidthButton())
    .tint(outlined ? .clear : color)
    .overlay(
      Capsule().strokeBorder(color, lineWidth: outlined ? 2 : 0).allowsHitTesting(false)
    )
    .modifier(PrimaryAction())
  }

  /// With what the style adds above and below, the button is 52 pt tall.
  private var labelHeight: CGFloat {
    if #available(watchOS 26.0, *) { return 26 }
    return 44
  }
}

extension Color {
  /// `#RRGGBB`, as the phone sends load colours; grey when unreadable.
  init(hex: String) {
    let digits = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
    guard digits.count == 6, let value = UInt32(digits, radix: 16) else {
      self = .gray
      return
    }
    self.init(
      red: Double((value >> 16) & 0xFF) / 255,
      green: Double((value >> 8) & 0xFF) / 255,
      blue: Double(value & 0xFF) / 255)
  }
}

/// A bordered button as wide as the screen. From watchOS 26 on the system
/// keeps a capsule narrower than its container, however wide the label is; a
/// rounded rectangle may span it, and with this radius it looks the same.
struct FullWidthButton: ViewModifier {
  func body(content: Content) -> some View {
    if #available(watchOS 26.0, *) {
      content.buttonBorderShape(.roundedRectangle(radius: 60)).buttonSizing(.flexible)
    } else {
      content.frame(maxWidth: .infinity)
    }
  }
}

/// Double tap (Series 9 and later) presses the screen's main button.
struct PrimaryAction: ViewModifier {
  func body(content: Content) -> some View {
    if #available(watchOS 11.0, *) {
      content.handGestureShortcut(.primaryAction)
    } else {
      content
    }
  }
}
