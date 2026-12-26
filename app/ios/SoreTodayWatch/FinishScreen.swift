import SwiftUI

/// W3·f: the set is done; what did it come to? Native wheels, the reps on
/// the left (in focus, the Crown turns it) and the weight or load on the
/// right (a tap focuses it). Each shows its neighbours above and below, so
/// it plainly scrolls, by finger or Crown. OK logs and moves on; untouched
/// it logs what the set started from: one press. The ✕ goes back to the
/// set, nothing logged.
struct FinishScreen: View {
  @EnvironmentObject private var store: WatchStore
  let flow: WorkoutFlow
  let wheels: FinishWheels
  @FocusState private var focused: CrownFocus?

  var body: some View {
    NavigationStack {
      VStack(spacing: 4) {
        HStack(alignment: .top, spacing: 6) {
          if let reps = wheels.reps { repsWheel(reps) }
          if let weights = wheels.weights {
            weightWheel(weights)
          } else if let labels = wheels.choices {
            choiceWheel(labels)
          }
        }
        MainButton(title: "OK", color: color) { store.confirmFinish() }
      }
      .toolbar {
        ToolbarItem(placement: .topBarLeading) {
          Button { store.cancelFinish() } label: { Image(systemName: "xmark") }
            .accessibilityLabel(Words.now.backToSet)
        }
      }
      .navigationTitle(title)
      .navigationBarTitleDisplayMode(.inline)
    }
    .onAppear { focused = flow.focus == .weight ? .weight : .reps }
    .onChange(of: focused) { _, now in if let now { store.focusWheel(now) } }
    .onChange(of: flow.focus) { _, now in if now != .none, now != focused { focused = now } }
  }

  private var title: String {
    guard let set = flow.currentSet, let exercise = flow.currentExercise else { return "" }
    return Display.setLabel(set, in: exercise)
  }

  private var color: Color { flow.currentSet?.isWarmup == true ? Theme.amber : Theme.teal }

  private func repsWheel(_ options: [Int]) -> some View {
    wheel(caption: Words.now.upper(Words.now.reps), target: .reps) {
      Picker(
        Words.now.reps,
        selection: Binding(
          get: { flow.shownValues?.reps ?? 0 }, set: { store.pickReps($0) })
      ) {
        ForEach(options, id: \.self) { Text("\($0)").font(Theme.number(26)).tag($0) }
      }
    }
  }

  private func weightWheel(_ options: [Double]) -> some View {
    let perKg = flow.view.perKg
    let unit = Words.now.upper(Words.now.unit(flow.view.unit))
    let caption = options.first == 0 ? "+\(unit)" : unit
    return wheel(caption: caption, target: .weight) {
      Picker(
        Words.now.weight,
        selection: Binding(
          get: { flow.shownValues?.weight ?? 0 }, set: { store.pickWeight($0) })
      ) {
        ForEach(options, id: \.self) { kg in
          Text(kg > 0 ? Display.weight(kg, perKg: perKg) : Words.now.bodyweight)
            .font(Theme.number(22)).minimumScaleFactor(0.6).tag(kg)
        }
      }
    }
  }

  private func choiceWheel(_ labels: [String]) -> some View {
    let colors = Dictionary(
      flow.currentExercise?.choices.map { ($0.label, $0.color) } ?? [],
      uniquingKeysWith: { a, _ in a })
    return wheel(caption: Words.now.upper(Words.now.load), target: .weight) {
      Picker(
        Words.now.load,
        selection: Binding(
          get: { flow.shownValues?.weightText ?? labels[0] }, set: { store.pickChoice($0) })
      ) {
        ForEach(labels, id: \.self) { label in
          HStack(spacing: 3) {
            if let hex = colors[label] ?? nil {
              Circle().fill(Color(hex: hex)).frame(width: 8, height: 8)
            }
            Text(label).font(.footnote.weight(.semibold)).minimumScaleFactor(0.6).lineLimit(1)
          }
          .tag(label)
        }
      }
    }
  }

  /// A wheel under its caption; the caption turns teal while the Crown
  /// turns this wheel.
  private func wheel<P: View>(caption: String, target: CrownFocus, picker: () -> P)
    -> some View
  {
    VStack(spacing: 1) {
      Text(caption).font(.caption2.weight(.semibold))
        .foregroundStyle(focused == target ? Theme.tealText : .secondary)
      picker()
        .pickerStyle(.wheel)
        .labelsHidden()
        .focused($focused, equals: target)
        .frame(minHeight: 70, maxHeight: 96)
    }
    .frame(maxWidth: .infinity)
  }
}
