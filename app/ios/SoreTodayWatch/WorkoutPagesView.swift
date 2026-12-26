import SwiftUI
import WatchKit

/// The workout's pages, swiped sideways as in Apple's Workout app: the
/// exercise's detail, the main action (the default), the stats, Now
/// Playing (docs/WATCH_APP.md, "Pages"). Back to the main page whenever
/// what it shows moves on (`MainMoment`) and when the wrist is raised.
struct WorkoutPagesView: View {
  @EnvironmentObject private var store: WatchStore
  @Environment(\.scenePhase) private var scenePhase
  @Environment(\.isLuminanceReduced) private var dimmed
  let flow: WorkoutFlow

  var body: some View {
    TabView(selection: $store.page) {
      ExerciseDetailPage(flow: flow) { store.page = .main }.tag(WorkoutPage.detail)
      MainActionPage(flow: flow).tag(WorkoutPage.main)
      WorkoutStatsPage(flow: flow) {
        store.showSummary()
        store.page = .main
      }.tag(WorkoutPage.stats)
      MediaPage().tag(WorkoutPage.media)
    }
    .tabViewStyle(.page(indexDisplayMode: .automatic))
    .onChange(of: MainMoment(flow)) { before, after in
      if MainMoment.returnsToMain(from: before, to: after) { store.page = .main }
    }
    // The wrist raised: back to what to do now.
    .onChange(of: scenePhase) { _, phase in if phase == .active { store.page = .main } }
    .onChange(of: dimmed) { _, isDimmed in if !isDimmed { store.page = .main } }
  }
}

/// Swipe right from the set: the exercise in focus — plan, notes, every
/// set where it stands, last time — then the other exercises to jump to
/// (W9).
struct ExerciseDetailPage: View {
  @EnvironmentObject private var store: WatchStore
  let flow: WorkoutFlow
  let onJump: () -> Void

  var body: some View {
    let rows = flow.detailRows
    List {
      if let exercise = flow.currentExercise {
        Section {
          VStack(alignment: .leading, spacing: 3) {
            Text(exercise.name).font(.headline).lineLimit(2)
            if let plan = Display.planLine(exercise.plan) {
              Text(plan).font(.footnote).foregroundStyle(Theme.tealText)
            }
            if let note = exercise.note { NoteLine(text: note, icon: "text.quote") }
            if let own = exercise.ownNote { NoteLine(text: own, icon: "pencil") }
          }
          .listRowBackground(Color.clear)
          .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 4, trailing: 4))
          ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
            DetailSetRowView(row: row, perKg: flow.view.perKg)
          }
        }
      }
      Section(Words.now.exercises) {
        ForEach(flow.view.exercises, id: \.key) { exercise in
          ExerciseJumpRow(flow: flow, exercise: exercise) {
            store.jump(to: exercise.key)
            onJump()
          }
        }
      }
    }
  }
}

private struct NoteLine: View {
  let text: String
  let icon: String

  var body: some View {
    Label(text, systemImage: icon)
      .font(.caption2)
      .foregroundStyle(.secondary)
      .lineLimit(3)
  }
}

/// One set of the detail page: its label, what it is, where it stands,
/// last time under it.
struct DetailSetRowView: View {
  let row: DetailSetRow
  let perKg: Double

  var body: some View {
    HStack(spacing: 6) {
      Image(systemName: icon).foregroundStyle(color).frame(width: 16)
      VStack(alignment: .leading, spacing: 0) {
        HStack {
          Text(row.label)
            .font(.footnote)
            .foregroundStyle(row.isWarmup ? .secondary : .primary)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
          Spacer(minLength: 4)
          if let values = row.values {
            Text(Display.short(values, perKg: perKg)).font(Theme.number(15)).lineLimit(1)
          }
        }
        if let last = row.last {
          Text(Words.now.last(values: Display.short(last, perKg: perKg)))
            .font(.caption2).foregroundStyle(.secondary)
        }
      }
    }
    .padding(.vertical, -2)
    .opacity(row.state == .passed ? 0.5 : 1)
    .listRowBackground(
      row.state == .current
        ? RoundedRectangle(cornerRadius: 8).fill(Theme.teal.opacity(0.25)) : nil)
  }

  private var icon: String {
    switch row.state {
    case .done: "checkmark.circle.fill"
    case .current: "arrow.right.circle.fill"
    case .upcoming: "circle"
    case .passed: "minus.circle"
    }
  }

  private var color: Color {
    switch row.state {
    case .done, .current: Theme.teal
    case .upcoming, .passed: .secondary
    }
  }
}

/// W9: an exercise with its sets done; a tap goes to it.
struct ExerciseJumpRow: View {
  let flow: WorkoutFlow
  let exercise: ExerciseView
  let onTap: () -> Void

  var body: some View {
    let (done, total) = flow.progress(of: exercise)
    Button(action: onTap) {
      HStack {
        ProgressRing(done: done, total: total)
        Text(exercise.name)
          .lineLimit(2)
          .strikethrough(exercise.skipped)
          .foregroundStyle(exercise.key == flow.cursor?.exerciseKey ? Theme.tealText : .primary)
      }
    }
    .disabled(exercise.isClosed || (total > 0 && done == total))
  }
}

/// Swipe left from the set: the workout so far, only what has data;
/// ending the workout under it.
struct WorkoutStatsPage: View {
  @EnvironmentObject private var store: WatchStore
  let flow: WorkoutFlow
  let onEnd: () -> Void

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 6) {
        TimelineView(.periodic(from: .now, by: 1)) { context in
          WatchStat(
            value: Display.clock(flow.view.elapsedSeconds(at: context.date)),
            label: flow.view.isPaused ? Words.now.paused : Words.now.elapsed, color: Theme.amber)
        }
        HeartRateStat(health: store.health)
        let line = flow.statsLine
        if let volume = line.volumeKg {
          WatchStat(
            value: Display.volume(volume, unit: flow.view.unit, perKg: flow.view.perKg),
            label: Words.now.volume)
        }
        if let sets = line.sets {
          WatchStat(value: "\(sets.done)/\(sets.total)", label: Words.now.sets)
        }
        Divider().padding(.vertical, 4)
        Button(role: .destructive, action: onEnd) {
          Label(Words.now.endWorkout, systemImage: "xmark").frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered).modifier(FullWidthButton())
        // Works with the phone away: ends the watch's Health session unsaved.
        Button { store.stopOnWatch() } label: {
          Label(Words.now.stopOnWatch, systemImage: "applewatch.slash").frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered).modifier(FullWidthButton())
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }
  }
}

/// The heart rate as the workout counts it: a strap the phone forwards,
/// or the watch's own sensor ([WatchStore.displayHeartRate]), naming a
/// strap; left out without one.
struct HeartRateStat: View {
  @EnvironmentObject private var store: WatchStore
  /// Observed so a new reading of the watch's own sensor redraws.
  @ObservedObject var health: HealthSession

  var body: some View {
    if let bpm = store.displayHeartRate {
      let source = store.heartSource
      WatchStat(
        value: Words.now.bpm(bpm: "\(bpm)"),
        label: source == WatchHeart.watchName ? Words.now.heartRate : Words.now.heartRateFrom(source: source),
        color: Theme.pink)
    }
  }
}

/// The last page: the system's Now Playing.
struct MediaPage: View {
  var body: some View {
    NowPlayingView()
  }
}
