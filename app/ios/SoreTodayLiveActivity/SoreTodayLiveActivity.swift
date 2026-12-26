import ActivityKit
import SwiftUI
import WidgetKit

@main
struct SoreTodayLiveActivityBundle: WidgetBundle {
  var body: some Widget { WorkoutLiveActivity() }
}

/// P2: zone pill, heart rate, segment and time left for cardio; exercise,
/// set and the rest counting down for strength. Countdowns tick by
/// themselves (`Text(timerInterval:)`). What shows when is decided by
/// `ContentState.shown` (LiveActivity/WorkoutActivityAttributes.swift):
/// once a rest is over the set due next shows without a timer, and once
/// stale (no update for a while, see `LiveActivityRules`) it says so and
/// shows no countdown or heart rate, as a killed app must not look live.
/// A tap opens the workout.
struct WorkoutLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: WorkoutActivityAttributes.self) { context in
      LockScreenView(
        attributes: context.attributes,
        state: context.state.shown(isStale: context.isStale, now: .now)
      )
      .padding()
      .activityBackgroundTint(.black.opacity(0.8))
      .activitySystemActionForegroundColor(.white)
      .widgetURL(context.attributes.link)
    } dynamicIsland: { context in
      let state = context.state.shown(isStale: context.isStale, now: .now)
      return DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          if state.restEndsAt != nil { RestLabel(language: state.language) } else { ZonePill(state: state) }
        }
        DynamicIslandExpandedRegion(.trailing) {
          if let rest = state.restEndsAt {
            Countdown(to: rest, width: 80).font(.title2.bold())
          } else {
            HeartText(state: state).font(.title2.bold())
          }
        }
        DynamicIslandExpandedRegion(.bottom) {
          VStack(alignment: .leading, spacing: 2) {
            Text(state.title).font(.headline).lineLimit(1)
            DetailText(state: state)
          }
          .frame(maxWidth: .infinity, alignment: .leading)
          .environment(\.locale, Words(state.language).locale)
        }
      } compactLeading: {
        if state.restEndsAt != nil {
          Image(systemName: "timer").foregroundStyle(color(nil))
        } else {
          Text(state.zone.map { Words(state.language).zoneShort(zone: "\($0)") } ?? "")
            .foregroundStyle(color(state.zone))
        }
      } compactTrailing: {
        if let bpm = state.heartRate {
          Text("\(bpm)").foregroundStyle(color(state.zone))
        } else if let ends = state.restEndsAt ?? state.endsAt {
          Countdown(to: ends, width: 44)
        }
      } minimal: {
        if let rest = state.restEndsAt {
          Countdown(to: rest, width: 36).font(.caption2.bold())
        } else {
          Text(state.zone.map { Words(state.language).zoneShort(zone: "\($0)") } ?? "•")
            .foregroundStyle(color(state.zone))
        }
      }
      .widgetURL(context.attributes.link)
    }
  }
}

private struct LockScreenView: View {
  let attributes: WorkoutActivityAttributes
  let state: WorkoutActivityAttributes.ContentState

  var body: some View {
    HStack(spacing: 12) {
      if state.zone != nil { ZonePill(state: state) }
      VStack(alignment: .leading, spacing: 2) {
        Text(attributes.workoutName).font(.caption).foregroundStyle(.secondary)
        Text(state.title).font(.headline)
        DetailText(state: state)
      }
      Spacer()
      if let rest = state.restEndsAt {
        VStack(alignment: .trailing, spacing: 0) {
          RestLabel(language: state.language)
          Countdown(to: rest, width: 96).font(.title.bold())
        }
      } else {
        HeartText(state: state).font(.title.bold())
      }
    }
    .foregroundStyle(.white)
    .environment(\.locale, Words(state.language).locale)
  }
}

/// Counts down to [end] by itself. A timer text takes all the width it is
/// given (it cannot measure what it will show), so it gets a fixed one.
private struct Countdown: View {
  let to: Date
  let width: CGFloat

  var body: some View {
    Text(timerInterval: Date.now...max(to, .now), countsDown: true)
      .monospacedDigit()
      .multilineTextAlignment(.trailing)
      .frame(width: width, alignment: .trailing)
  }
}

private struct RestLabel: View {
  let language: String?

  var body: some View {
    Label(Words(language).phaseRest, systemImage: "timer")
      .font(.caption.bold())
      .foregroundStyle(color(nil))
      .environment(\.locale, Words(language).locale)
  }
}

private struct ZonePill: View {
  let state: WorkoutActivityAttributes.ContentState

  var body: some View {
    let words = Words(state.language)
    Text(state.zone.map { words.upper(words.zone(zone: "\($0)")) } ?? "")
      .font(.caption.bold())
      .padding(.horizontal, 8).padding(.vertical, 4)
      .background(color(state.zone), in: Capsule())
  }
}

private struct HeartText: View {
  let state: WorkoutActivityAttributes.ContentState

  var body: some View {
    if let bpm = state.heartRate {
      Text("♥ \(bpm)").foregroundStyle(color(state.zone))
    }
  }
}

private struct DetailText: View {
  let state: WorkoutActivityAttributes.ContentState

  var body: some View {
    HStack(spacing: 4) {
      Text(state.detail)
      if let ends = state.endsAt, ends > .now {
        Text(timerInterval: Date.now...ends, countsDown: true).monospacedDigit()
      }
    }
    .font(.subheadline)
  }
}

private func color(_ zone: Int?) -> Color {
  guard let zone, (1...5).contains(zone) else { return Color(red: 0.23, green: 0.55, blue: 0.55) }
  let value = workoutZoneColors[zone - 1]
  return Color(
    red: Double((value >> 16) & 0xFF) / 255, green: Double((value >> 8) & 0xFF) / 255,
    blue: Double(value & 0xFF) / 255)
}
