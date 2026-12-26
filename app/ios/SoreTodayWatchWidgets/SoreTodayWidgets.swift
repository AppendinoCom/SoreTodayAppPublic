import SwiftUI
import WidgetKit

/// W14: complications and the Smart Stack widget. They show what the watch
/// app last wrote (`ComplicationSnapshot`); the app reloads them when it
/// changes. A rest counts down by itself (`Text(timerInterval:)`).
@main
struct SoreTodayWidgets: WidgetBundle {
  var body: some Widget { WorkoutWidget() }
}

struct WorkoutWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "workout", provider: SnapshotProvider()) { entry in
      WorkoutWidgetView(snapshot: entry.snapshot)
        .environment(\.locale, Words.now.locale)
        .containerBackground(.black, for: .widget)
    }
    .configurationDisplayName("Sore Today")
    .description(Words.now.widgetAbout)
    .supportedFamilies([.accessoryCircular, .accessoryCorner, .accessoryRectangular, .accessoryInline])
  }
}

struct SnapshotEntry: TimelineEntry {
  let date: Date
  let snapshot: ComplicationSnapshot
}

struct SnapshotProvider: TimelineProvider {
  private var current: ComplicationSnapshot {
    ComplicationSnapshot.load(from: UserDefaults(suiteName: ComplicationSnapshot.appGroup))
  }

  func placeholder(in context: Context) -> SnapshotEntry {
    SnapshotEntry(date: .now, snapshot: ComplicationSnapshot(today: "Push A · " + Words.now.week(week: "3")))
  }

  func getSnapshot(in context: Context, completion: @escaping (SnapshotEntry) -> Void) {
    completion(SnapshotEntry(date: .now, snapshot: current))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<SnapshotEntry>) -> Void) {
    var entries = [SnapshotEntry(date: .now, snapshot: current)]
    // When the rest is over, show the set without the countdown.
    if let ends = current.restEndsAt, ends > .now {
      var after = current
      after.restEndsAt = nil
      entries.append(SnapshotEntry(date: ends, snapshot: after))
    }
    completion(Timeline(entries: entries, policy: .never))
  }
}

struct WorkoutWidgetView: View {
  @Environment(\.widgetFamily) private var family
  let snapshot: ComplicationSnapshot

  private let teal = Color(red: 0x5F / 255, green: 0xB3 / 255, blue: 0xB3 / 255)

  var body: some View {
    switch family {
    case .accessoryCircular: circular
    case .accessoryCorner:
      Image(systemName: "flame.fill").foregroundStyle(teal)
        .widgetLabel { inlineText }
    case .accessoryInline: inlineText
    default: rectangular
    }
  }

  @ViewBuilder
  private var circular: some View {
    if let ends = snapshot.restEndsAt, ends > .now {
      Text(timerInterval: Date.now...ends, countsDown: true)
        .font(.system(.body, design: .rounded).monospacedDigit())
        .multilineTextAlignment(.center)
    } else if let set = snapshot.set {
      Text(set).font(.system(.footnote, design: .rounded)).minimumScaleFactor(0.6)
    } else {
      Image(systemName: "flame.fill").font(.title2).foregroundStyle(teal)
    }
  }

  @ViewBuilder
  private var inlineText: some View {
    if let ends = snapshot.restEndsAt, ends > .now {
      Text(Words.now.phaseRest + " ") + Text(timerInterval: Date.now...ends, countsDown: true)
    } else if let exercise = snapshot.exercise {
      Text([exercise, snapshot.set].compactMap { $0 }.joined(separator: " · "))
    } else {
      Text(snapshot.today.map { Words.now.todayIs(name: $0) } ?? "Sore Today")
    }
  }

  private var rectangular: some View {
    VStack(alignment: .leading, spacing: 1) {
      if let exercise = snapshot.exercise {
        Text(exercise).font(.headline).lineLimit(1)
        Text(snapshot.set ?? "").font(.footnote).foregroundStyle(.secondary)
        if let ends = snapshot.restEndsAt, ends > .now {
          (Text(Words.now.phaseRest + " ") + Text(timerInterval: Date.now...ends, countsDown: true))
            .font(.footnote).foregroundStyle(teal)
        }
      } else {
        Text(Words.now.today).font(.footnote).foregroundStyle(teal)
        Text(snapshot.today ?? Words.now.nothingPlanned).font(.headline).lineLimit(2)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}
