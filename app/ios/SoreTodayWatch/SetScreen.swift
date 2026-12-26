import SwiftUI
import WatchKit

/// W3: one set. A value typed on the phone for this set is the big
/// target, labelled as entered on the phone (`EnteredCaption`).
/// Otherwise, where Suggested and Last time differ they are the two big
/// chips of the screen, one tap picks which the set starts from
/// (`StartLines`); otherwise the biggest line is the one value, labelled
/// under it. The rep range and RIR ride on the set line, so Done stays on
/// screen on a 40 mm watch. Done opens
/// the finish step's wheels (W3·f); a set by time starts and stops (W6).
/// A long press opens the set menu (W4). With the wrist down (W13) only
/// the essentials stay.
struct SetScreen: View {
  @EnvironmentObject private var store: WatchStore
  @Environment(\.isLuminanceReduced) private var dimmed
  let flow: WorkoutFlow
  @State private var menu = false

  var body: some View {
    if let exercise = flow.currentExercise, let set = flow.currentSet,
      let values = flow.shownValues
    {
      ScrollView {
        VStack(alignment: .leading, spacing: 3) {
          if !dimmed {
            StatusRow(health: store.health, workout: flow.view)
            PhoneHint()
          }
          Text(exercise.name).font(.headline).lineLimit(1)
          setLabel(set, exercise)
          if set.isTimed {
            TimedTarget(flow: flow, seconds: values.seconds ?? 0)
          } else if !dimmed, let choice = flow.startChoice, choice.usesEntered {
            targetRow(values, set)
            EnteredCaption(canChange: flow.canSetEnteredAside) { store.setEnteredAside() }
          } else if !dimmed, let choice = flow.startChoice, choice.offersBoth {
            StartLines(choice: choice, perKg: flow.view.perKg) { store.chooseStart($0) }
            if choice.enteredAside { UsePhoneLine { store.useEntered() } }
          } else {
            targetRow(values, set)
            if !dimmed, let choice = flow.startChoice {
              if choice.suggested != nil || choice.last != nil { StartCaption(choice: choice) }
              if choice.enteredAside { UsePhoneLine { store.useEntered() } }
            }
          }
          mainButton(set)
          if !dimmed {
            Button(Words.now.skipSet) { store.skipSet() }
              .font(.footnote).buttonStyle(.plain).foregroundStyle(.secondary)
              .frame(maxWidth: .infinity)
          }
        }
      }
      .onLongPressGesture { menu = true }
      .sheet(isPresented: $menu) { SetMenu(flow: flow) }
    }
  }

  private func setLabel(_ set: SetView, _ exercise: ExerciseView) -> some View {
    HStack(spacing: 4) {
      if let tag = flow.supersetTag {
        Text(tag).font(.caption2.bold()).padding(.horizontal, 4)
          .background(Theme.teal, in: Capsule())
      }
      Text(Display.setLabel(set, in: exercise))
        .font(.footnote)
        .foregroundStyle(set.isWarmup ? Theme.amber : .secondary)
      if let range = Display.repRange(set) {
        Text("· \(range)").font(.footnote).foregroundStyle(.secondary)
      }
      if !dimmed, let rir = flow.shownValues?.rir ?? set.rir, !set.isWarmup, set.rir != nil {
        Text("· RIR \(Display.number(rir))").font(.footnote).foregroundStyle(Theme.tealText)
      }
    }
    .lineLimit(1).minimumScaleFactor(0.7)
  }

  /// Done, or Start for a set by time that has not started (W6). With the
  /// wrist down the button is an outline.
  @ViewBuilder
  private func mainButton(_ set: SetView) -> some View {
    let color = set.isWarmup ? Theme.amber : Theme.teal
    if set.isTimed, case .set = flow.phase {
      MainButton(title: Words.now.start, color: color, outlined: dimmed) { store.startTimer() }
    } else {
      MainButton(title: Words.now.done, color: color, outlined: dimmed) { store.done() }
    }
  }

  /// The biggest text: weight × reps the set starts from. Changed on the
  /// finish step's wheels, not here.
  private func targetRow(_ values: SetValues, _ set: SetView) -> some View {
    let perKg = flow.view.perKg
    let load =
      values.weightText
      ?? values.weight.map { $0 > 0 ? Display.weight($0, perKg: perKg) : Words.now.bodyweight } ?? Words.now.bodyweight
    let unit = values.weightText == nil && (values.weight ?? 0) > 0 ? Words.now.unit(flow.view.unit) : ""
    let dot = set.kind == "choice"
      ? flow.currentExercise?.choices.first { $0.label == values.weightText }?.color
      : nil
    return HStack(alignment: .firstTextBaseline, spacing: 4) {
      if let dot { Circle().fill(Color(hex: dot)).frame(width: 10, height: 10) }
      Text(load).font(Theme.number(30)).minimumScaleFactor(0.5).lineLimit(1)
      if !unit.isEmpty { Text(unit).font(.caption2).foregroundStyle(.secondary) }
      Text("×").font(Theme.number(20)).foregroundStyle(.secondary)
      Text(values.reps.map(String.init) ?? "–").font(Theme.number(30)).lineLimit(1)
    }
    .accessibilityElement(children: .combine)
  }
}

/// W6: a set by time. Before Start the target; then the time counting up,
/// with a haptic at the target.
struct TimedTarget: View {
  let flow: WorkoutFlow
  let seconds: Int

  var body: some View {
    if case .timing(let since) = flow.phase {
      TimelineView(.periodic(from: since, by: 1)) { context in
        let ran = Int(context.date.timeIntervalSince(since))
        Text(Display.clock(ran))
          .font(Theme.number(34))
          .foregroundStyle(ran >= seconds && seconds > 0 ? Theme.green : .primary)
          .onChange(of: ran == seconds) { _, reached in
            if reached { WKInterfaceDevice.current().play(.notification) }
          }
      }
    } else {
      Text(Display.clock(seconds)).font(Theme.number(34))
    }
  }
}
