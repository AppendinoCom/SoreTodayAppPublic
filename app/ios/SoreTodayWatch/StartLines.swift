import SwiftUI

/// W3: what the set starts from, when Suggested and Last time differ. Two
/// big chips side by side: Suggested (today's tip, teal, a sparkle) and
/// Last time (what was done last time, blue, a clock). The picked one is
/// filled and ticked; one tap on the other picks it. They stand in for the
/// big target line, so the numbers stay large and Done stays on screen.
struct StartLines: View {
  let choice: StartChoice
  let perKg: Double
  let onPick: (StartSource) -> Void

  var body: some View {
    if let suggested = choice.suggested, let last = choice.last {
      HStack(spacing: 4) {
        chip(.suggested, suggested)
        chip(.last, last)
      }
    }
  }

  private func chip(_ source: StartSource, _ values: SetValues) -> some View {
    let picked = choice.picked == source
    let color = StartSourceLook.color(source)
    return Button {
      onPick(source)
    } label: {
      VStack(alignment: .leading, spacing: 0) {
        HStack(spacing: 2) {
          Image(systemName: picked ? "checkmark.circle.fill" : StartSourceLook.icon(source))
          Text(StartSourceLook.title(source))
        }
        .font(.system(size: 11, weight: .bold))
        .foregroundStyle(picked ? .white : color)
        .lineLimit(1).minimumScaleFactor(0.7)
        Text(Display.short(values, perKg: perKg))
          .font(Theme.number(24)).lineLimit(1).minimumScaleFactor(0.45)
          .foregroundStyle(picked ? .white : .primary)
      }
      .padding(.horizontal, 6).padding(.vertical, 4)
      .frame(maxWidth: .infinity, minHeight: 46, alignment: .leading)
      .background(
        RoundedRectangle(cornerRadius: 12)
          .fill(picked ? color.opacity(0.9) : Color.white.opacity(0.08))
      )
      .overlay(
        RoundedRectangle(cornerRadius: 12)
          .stroke(color.opacity(picked ? 0 : 0.7), lineWidth: 1.5)
      )
    }
    .buttonStyle(.plain)
    .accessibilityLabel("\(StartSourceLook.title(source)) \(Display.short(values, perKg: perKg))")
    .accessibilityAddTraits(picked ? .isSelected : [])
  }
}

/// Under the big target when there is nothing to pick: where it comes
/// from. Words.now.suggestedSame, or just one of them.
struct StartCaption: View {
  let choice: StartChoice

  var body: some View {
    let source: StartSource = choice.suggested != nil ? .suggested : .last
    HStack(spacing: 3) {
      Image(systemName: StartSourceLook.icon(source))
        .foregroundStyle(StartSourceLook.color(source))
      Text(text).foregroundStyle(.secondary)
    }
    .font(.caption2).lineLimit(1).minimumScaleFactor(0.7)
  }

  private var text: String {
    if choice.isSame { return Words.now.suggestedSame }
    return choice.suggested != nil ? Words.now.suggestedOnly : Words.now.lastTime
  }
}

/// Under the big target when it was typed on the phone for this set:
/// where it comes from. Where the suggestion or last time would start the
/// set elsewhere, a tap sets the phone's value aside for them.
struct EnteredCaption: View {
  let canChange: Bool
  let onChange: () -> Void

  var body: some View {
    let label = HStack(spacing: 3) {
      Image(systemName: "iphone")
      Text(Words.now.enteredOnPhone).foregroundStyle(.primary)
      if canChange {
        Spacer(minLength: 2)
        Text(Words.now.enteredOther).foregroundStyle(Theme.tealText)
        Image(systemName: "chevron.right").foregroundStyle(Theme.tealText)
      }
    }
    .font(.caption2).lineLimit(1).minimumScaleFactor(0.7)
    if canChange {
      Button(action: onChange) { label.contentShape(Rectangle()) }
        .buttonStyle(.plain)
        .accessibilityLabel(Words.now.enteredShowOthers)
    } else {
      label
    }
  }
}

/// While a value typed on the phone is set aside: one tap goes back to it.
struct UsePhoneLine: View {
  let onUse: () -> Void

  var body: some View {
    Button(action: onUse) {
      HStack(spacing: 3) {
        Image(systemName: "iphone")
        Text(Words.now.usePhone)
      }
      .font(.caption2).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.7)
    }
    .buttonStyle(.plain)
  }
}

/// How each starting point looks, the same everywhere on the watch.
enum StartSourceLook {
  static func title(_ source: StartSource) -> String {
    Words.now.upper(source == .suggested ? Words.now.suggested : Words.now.lastTime)
  }

  static func icon(_ source: StartSource) -> String {
    source == .suggested ? "sparkles" : "clock.arrow.circlepath"
  }

  static func color(_ source: StartSource) -> Color {
    source == .suggested ? Theme.tealText : Theme.blue
  }
}
