import SwiftUI

/// W4: the long-press menu of the set screen, one tap each.
struct SetMenu: View {
  @EnvironmentObject private var store: WatchStore
  @Environment(\.dismiss) private var dismiss
  let flow: WorkoutFlow

  var body: some View {
    NavigationStack {
      List {
        if hasOpenWarmups {
          action(Words.now.warmupsDone, "flame") { store.warmupsDone() }
        }
        action(Words.now.skipSet, "forward") { store.skipSet() }
        action(Words.now.addSet, "plus") { store.addSet() }
        if let exercise = flow.currentExercise, !exercise.substitutes.isEmpty {
          NavigationLink {
            SwapList(exercise: exercise) { dismiss() }
          } label: {
            Label(Words.now.changeExercise, systemImage: "arrow.triangle.2.circlepath")
          }
        }
        action(Words.now.skipExercise, "forward.end") { store.skipExercise() }
        if flow.canCompleteExercise {
          action(Words.now.completeExercise, "checkmark.circle") { store.completeExercise() }
        }
        if let rir = flow.currentSet?.rir {
          NavigationLink {
            EffortPicker(start: Int(flow.shownValues?.rir ?? rir)) { chosen in
              store.setEffort(chosen)
              dismiss()
            }
          } label: {
            Label(Words.now.effort, systemImage: "gauge.medium")
          }
        }
        // The end of the whole workout, also reachable here (W11).
        action(Words.now.endWorkout, "xmark.circle") { store.showSummary() }
        if let note = flow.currentExercise?.note {
          NavigationLink {
            ScrollView { Text(note).font(.footnote).frame(maxWidth: .infinity, alignment: .leading) }
              .navigationTitle(Words.now.notes)
          } label: {
            Label(Words.now.notes, systemImage: "text.alignleft")
          }
        }
      }
      .navigationTitle(flow.currentExercise?.name ?? "")
    }
  }

  private var hasOpenWarmups: Bool {
    guard let exercise = flow.currentExercise else { return false }
    return exercise.sets.contains {
      $0.isWarmup
        && !flow.isLogged(SetRef(exerciseKey: exercise.key, setType: $0.type, index: $0.index))
    }
  }

  private func action(_ title: String, _ icon: String, _ run: @escaping () -> Void) -> some View {
    Button {
      run()
      dismiss()
    } label: {
      Label(title, systemImage: icon)
    }
  }
}

/// W10: the phone's substitutes, best first; a tap swaps for this workout.
struct SwapList: View {
  @EnvironmentObject private var store: WatchStore
  let exercise: ExerciseView
  let onDone: () -> Void

  var body: some View {
    List {
      ForEach(exercise.substitutes) { substitute in
        Button {
          store.swap(to: substitute.id)
          onDone()
        } label: {
          VStack(alignment: .leading, spacing: 2) {
            Text(substitute.name).lineLimit(2)
            Text(substitute.reason).font(.caption2).foregroundStyle(.secondary)
          }
        }
      }
      Text(Words.now.moreOnIphone).font(.caption2).foregroundStyle(.secondary)
    }
    .navigationTitle(Words.now.change)
  }
}

/// Effort: the reps in reserve for this set, 0–4+, with the Crown.
struct EffortPicker: View {
  let start: Int
  let onDone: (Int) -> Void
  @State private var value: Double = 0

  var body: some View {
    VStack(spacing: 6) {
      Text(Words.now.repsInReserve).font(.footnote).foregroundStyle(.secondary)
      Text(Int(value) >= 4 ? "4+" : "\(Int(value))")
        .font(Theme.number(44))
        .focusable()
        .digitalCrownRotation(
          $value, from: 0, through: 4, by: 1, sensitivity: .low,
          isContinuous: false, isHapticFeedbackEnabled: true)
      MainButton(title: Words.now.done, color: Theme.teal) { onDone(Int(value)) }
    }
    .onAppear { value = Double(min(max(start, 0), 4)) }
  }
}
