import SwiftUI

/// W1/W2: today's program day from the phone with a big Start. A workout
/// started on the iPhone opens by itself instead (W16).
struct StartScreen: View {
  @EnvironmentObject private var store: WatchStore

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 6) {
        Text(Date.now.formatted(.dateTime.weekday(.wide).day().month().locale(Words.now.locale)))
          .font(.footnote).foregroundStyle(.secondary)
        if store.isStarting {
          ProgressView()
          Text(Words.now.startingOnIphone).font(.footnote).foregroundStyle(.secondary)
        } else if let held = store.heldWorkout {
          // Stopped on the watch while the phone still has it open, or only
          // opened there: it comes here by itself once a set is done.
          Text(held.name.isEmpty ? Words.now.workout : held.name).font(.title3.weight(.semibold))
            .lineLimit(2)
          Text(Words.now.openOnIphone).font(.footnote).foregroundStyle(.secondary)
          MainButton(title: Words.now.follow) { store.resumeHeld() }
        } else if let today = store.today {
          Text(today.name).font(.title3.weight(.semibold)).lineLimit(2)
          Text(Display.todayLine(today)).font(.footnote).foregroundStyle(.secondary)
          if store.phoneReachable || store.preview != nil {
            MainButton(title: Words.now.start) { store.requestStart() }
            if !store.phoneReachable {
              Label(Words.now.iphoneAway, systemImage: "iphone.slash")
                .font(.caption2).foregroundStyle(.secondary)
            }
          } else {
            // W15: nothing cached to start from.
            MainButton(title: Words.now.start) {}.disabled(true).opacity(0.4)
            Text(Words.now.needsIphone).font(.footnote).foregroundStyle(.secondary)
          }
        } else if store.phoneSeen {
          Text(Words.now.noProgramDay).font(.headline)
          Text(Words.now.startOnIphone)
            .font(.footnote).foregroundStyle(.secondary)
        } else {
          Text(Words.now.openApp).font(.headline)
          Text(Words.now.comesFromIphone).font(.footnote).foregroundStyle(.secondary)
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }
  }
}

/// W8: the next exercise, started with one tap.
struct NextExerciseScreen: View {
  @EnvironmentObject private var store: WatchStore
  let flow: WorkoutFlow
  let next: SetRef

  var body: some View {
    let exercise = flow.exercise(next.exerciseKey)
    let set = flow.set(next)
    VStack(alignment: .leading, spacing: 6) {
      Text(Words.now.next).font(.footnote).foregroundStyle(.secondary)
      Text(exercise?.name ?? "").font(.title3.weight(.semibold)).lineLimit(2)
      if let exercise, let set {
        let count = exercise.sets.filter { !$0.isWarmup }.count
        Text("\(Words.now.setCount(count)) · \(Display.short(set.suggested, perKg: flow.view.perKg))")
          .font(.footnote).foregroundStyle(.secondary)
      }
      Spacer(minLength: 0)
      MainButton(title: Words.now.start) { store.startNextExercise() }
    }
  }
}

/// W11: what the workout came to; Save ends it and saves it to Health.
struct SummaryScreen: View {
  @EnvironmentObject private var store: WatchStore
  let flow: WorkoutFlow
  @State private var confirmsDiscard = false

  var body: some View {
    let summary = FlowSummary(flow, now: Date())
    ScrollView {
      VStack(alignment: .leading, spacing: 4) {
        Text(flow.view.name.isEmpty ? Words.now.workout : flow.view.name).font(.headline)
        row(Words.now.time, Display.clock(summary.duration))
        row(Words.now.sets, "\(summary.sets)")
        row(Words.now.volume, "\(Display.weight(summary.volumeKg, perKg: flow.view.perKg)) \(Words.now.unit(flow.view.unit))")
        MainButton(title: Words.now.finishWorkout, color: Theme.green) { store.save() }
        if store.flow != nil, store.finishedFlow != nil {
          Button(Words.now.resume) { store.resume() }
            .buttonStyle(.bordered).modifier(FullWidthButton())
          // Ended here, not on the phone: it may be thrown away instead.
          Button(Words.now.discard, role: .destructive) { confirmsDiscard = true }
            .buttonStyle(.bordered).modifier(FullWidthButton())
        }
        if !store.phoneConnected {
          Text(Words.now.finishOffline)
            .font(.caption2).foregroundStyle(.secondary)
        }
      }
    }
    .confirmationDialog(Words.now.discardQuestion, isPresented: $confirmsDiscard) {
      Button(Words.now.discardWorkout, role: .destructive) { store.discard() }
      Button(Words.now.keepIt, role: .cancel) {}
    } message: {
      Text(Words.now.discardNote)
    }
  }

  private func row(_ title: String, _ value: String) -> some View {
    HStack {
      Text(title).foregroundStyle(.secondary)
      Spacer()
      Text(value).font(Theme.number(17))
    }
  }
}
