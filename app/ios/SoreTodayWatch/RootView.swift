import SwiftUI

/// Picks the screen: the summary of a finished workout, the workout in
/// progress on its pages, or Start.
struct RootView: View {
  @EnvironmentObject private var store: WatchStore

  var body: some View {
    content.sheet(isPresented: $store.asksIfStillGoing) { StillGoingScreen() }
      // Drawn anew when the phone's language changes.
      .id(store.language)
      .environment(\.locale, Words.now.locale)
  }

  private var content: some View {
    Group {
      if let done = store.finishedFlow {
        SummaryScreen(flow: done)
      } else if let summary = store.cardioSummary {
        CardioSummaryScreen(cardio: summary)
      } else if store.asksCardioEffort {
        CardioEffortScreen()
      } else if let cardio = store.cardio {
        CardioPages(cardio: cardio)
      } else if let flow = store.flow {
        WorkoutPagesView(flow: flow)
      } else {
        StartScreen()
      }
    }
  }
}

/// The screen of the workout's phase.
struct MainActionPage: View {
  let flow: WorkoutFlow

  var body: some View {
    switch flow.phase {
    case .set where flow.currentExercise?.cardio != nil:
      CardioStartScreen(flow: flow, info: flow.currentExercise!.cardio!)
    case .set, .timing: SetScreen(flow: flow)
    case .finish:
      if let wheels = flow.finishWheels {
        FinishScreen(flow: flow, wheels: wheels)
      } else {
        SetScreen(flow: flow)
      }
    case .rest(let endsAt, _): RestScreen(flow: flow, endsAt: endsAt)
    case .nextExercise(let next): NextExerciseScreen(flow: flow, next: next)
    case .summary: SummaryScreen(flow: flow)
    }
  }
}

struct ProgressRing: View {
  let done: Int
  let total: Int

  var body: some View {
    ZStack {
      Circle().stroke(Theme.teal.opacity(0.3), lineWidth: 3)
      Circle()
        .trim(from: 0, to: total == 0 ? 0 : CGFloat(done) / CGFloat(total))
        .stroke(Theme.teal, lineWidth: 3)
        .rotationEffect(.degrees(-90))
      Text("\(done)").font(.caption2)
    }
    .frame(width: 24, height: 24)
  }
}

/// The small top row: the workout's time without its pauses (Words.now.paused
/// while it stands still), heart rate (a forwarded strap's when it counts,
/// [WatchStore.displayHeartRate]), the phone link.
struct StatusRow: View {
  @EnvironmentObject private var store: WatchStore
  /// Observed so a new reading of the watch's own sensor redraws.
  @ObservedObject var health: HealthSession
  let workout: WorkoutView

  var body: some View {
    HStack(spacing: 6) {
      TimelineView(.periodic(from: .now, by: 1)) { context in
        Text(Display.clock(workout.elapsedSeconds(at: context.date)))
      }
      if workout.isPaused {
        Text(Words.now.paused).foregroundStyle(Theme.amber)
      }
      Spacer(minLength: 0)
      Image(systemName: "heart.fill").foregroundStyle(Theme.pink)
      Text(store.displayHeartRate.map(String.init) ?? "--")
      Image(systemName: store.phoneConnected ? "iphone" : "iphone.slash")
        .foregroundStyle(store.phoneConnected ? Theme.tealText : .gray)
    }
    .font(Theme.number(13))
    .foregroundStyle(.secondary)
  }
}


/// A workout gone quiet (docs/watch/protocol.md): asks instead of holding
/// the screen; every answer works with the phone away.
struct StillGoingScreen: View {
  @EnvironmentObject private var store: WatchStore

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 8) {
        Text(Words.now.stillGoing).font(.headline)
        Text(store.phoneReachable ? Words.now.nothingLogged : Words.now.iphoneUnreachable)
          .font(.footnote).foregroundStyle(.secondary)
        MainButton(title: Words.now.keepGoing) { store.keepGoing() }
        Button(Words.now.endWorkout) { store.endFromQuestion() }
          .buttonStyle(.bordered).modifier(FullWidthButton())
        Button(Words.now.stopOnWatch, role: .destructive) { store.stopOnWatch() }
          .buttonStyle(.bordered).modifier(FullWidthButton())
        Text(Words.now.stopSavesNothing).font(.caption2)
          .foregroundStyle(.secondary)
      }
    }
    .interactiveDismissDisabled()
  }
}

/// While the phone app does not answer: sets are kept on the watch and
/// reach the phone when it is back. Nothing is blocked.
struct PhoneHint: View {
  @EnvironmentObject private var store: WatchStore

  var body: some View {
    if !store.phoneConnected {
      Label(Words.now.notConnected, systemImage: "iphone.slash")
        .font(.caption2).foregroundStyle(.secondary).lineLimit(1)
        .accessibilityLabel(Words.now.notConnectedKept)
    }
  }
}
