import SwiftUI

/// W5: the rest counting down in a ring and what comes next (exercise,
/// set, target, RIR), so the lifter can load it while resting; with the
/// wrist down too. The reps and weight of the set just done were said on
/// the finish step (W3·f) before the rest, so the rest asks nothing.
struct RestScreen: View {
  @EnvironmentObject private var store: WatchStore
  let flow: WorkoutFlow
  let endsAt: Date
  @State private var startedAt = Date()
  @Environment(\.isLuminanceReduced) private var dimmed
  @State private var crown = 0.0
  @State private var applied = 0.0

  var body: some View {
    TimelineView(.periodic(from: .now, by: 1)) { context in
      let left = max(0, Int(endsAt.timeIntervalSince(context.date).rounded(.up)))
      let total = max(1, endsAt.timeIntervalSince(startedAt))
      VStack(spacing: 4) {
        if !dimmed { PhoneHint() }
        ZStack {
          Circle().stroke(ring.opacity(0.25), lineWidth: 6)
          Circle()
            .trim(from: 0, to: CGFloat(Double(left) / total))
            .stroke(ring, style: StrokeStyle(lineWidth: 6, lineCap: .round))
            .rotationEffect(.degrees(-90))
          countdown(left: left, now: context.date)
        }
        .frame(height: 80)
        NextSetBlock(line: flow.nextSetLine)
        if !dimmed {
          Button(Words.now.skip) { store.skipRest() }
            .buttonStyle(.bordered).modifier(FullWidthButton()).modifier(PrimaryAction())
        }
      }
    }
    .focusable()
    .digitalCrownRotation(
      $crown, from: -10_000, through: 10_000, by: 1, sensitivity: .low,
      isContinuous: true, isHapticFeedbackEnabled: true
    )
    // Each Crown detent is 15 s more or less rest (W5).
    .onChange(of: crown) { _, value in
      let steps = Int(value - applied)
      guard steps != 0 else { return }
      applied += Double(steps)
      store.extendRest(by: steps * 15)
    }
  }

  /// The time left in minutes and seconds, the wrist down too (W13). With
  /// the wrist down the system updates the screen less often, but keeps a
  /// timer text counting (Apple, "Designing your app for the Always On
  /// state"); the strength workout's Health session keeps the app on
  /// screen. Raised, the timeline's own second drives it.
  @ViewBuilder
  private func countdown(left: Int, now: Date) -> some View {
    if dimmed {
      Text(timerInterval: Display.restInterval(now: now, endsAt: endsAt), countsDown: true)
        .font(Theme.number(32)).monospacedDigit().multilineTextAlignment(.center)
        .accessibilityLabel(Display.restClock(left, dimmed: true))
    } else {
      Text(Display.restClock(left, dimmed: false)).font(Theme.number(32))
    }
  }

  /// Amber after a warm-up (W7), teal otherwise.
  private var ring: Color {
    flow.currentSet?.isWarmup == true ? Theme.amber : Theme.teal
  }
}

/// What comes after the rest, readable at a glance: the exercise (teal
/// when it is the next one), the target to load, the set and its RIR.
/// `nil`: the rest follows the last set.
struct NextSetBlock: View {
  let line: NextSetLine?

  var body: some View {
    if let line {
      VStack(spacing: 0) {
        Text(line.isNewExercise ? Words.now.nextIs(name: line.exercise) : line.exercise)
          .font(.caption2).lineLimit(1)
          .foregroundStyle(line.isNewExercise ? Theme.tealText : .secondary)
        Text(line.target)
          .font(.headline).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
        Text([line.label, line.rir].compactMap { $0 }.joined(separator: " · "))
          .font(.caption2).lineLimit(1)
          .foregroundStyle(line.isWarmup ? Theme.amber : .secondary)
      }
    } else {
      Text(Words.now.nothingNext).font(.footnote).foregroundStyle(.secondary)
    }
  }
}
