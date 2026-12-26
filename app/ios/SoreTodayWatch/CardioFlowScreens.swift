import SwiftUI

/// Before a cardio exercise: what comes, the place to pick for walks and
/// swims (remembered), and Start.
struct CardioStartScreen: View {
  @EnvironmentObject private var store: WatchStore
  let flow: WorkoutFlow
  let info: CardioView
  @State private var place: String = ""

  var body: some View {
    ScrollView {
      VStack(spacing: 8) {
        Text(flow.currentExercise?.name ?? "").font(.headline)
        Text(summary).font(.footnote).foregroundStyle(.secondary)
        if !choices.isEmpty {
          Picker(Words.now.where, selection: $place) {
            ForEach(choices, id: \.0) { choice in Text(choice.1).tag(choice.0) }
          }
          .frame(height: 50)
        }
        MainButton(title: Words.now.start, color: Theme.teal) {
          store.startCardio(location: place.isEmpty ? info.location : place)
        }
      }
    }
    .onAppear {
      place = choices.isEmpty ? info.location : (store.lastLocation(for: info) ?? choices[0].0)
    }
  }

  private var choices: [(String, String)] {
    guard info.location == "ask" else { return [] }
    return info.activity == "swimming"
      ? [("pool", Words.now.pool), ("openWater", Words.now.openWater)]
      : [("outdoor", Words.now.outdoor), ("indoor", Words.now.indoor)]
  }

  private var summary: String {
    let segments = flow.cursor.map { flow.cardioSegments(of: $0.exerciseKey) } ?? []
    let seconds = segments.compactMap(\.seconds).reduce(0, +)
    let parts = segments.count == 1 ? "" : " · " + Words.now.segmentCount(segments.count)
    return seconds > 0 ? Display.clock(seconds) + parts : Words.now.segmentCount(segments.count)
  }
}

/// "How did it feel" 1–10 with the Crown, after sessions judged by effort.
struct CardioEffortScreen: View {
  @EnvironmentObject private var store: WatchStore
  @State private var value = 5.0

  var body: some View {
    VStack(spacing: 6) {
      Text(Words.now.howDidItFeel).font(.footnote).foregroundStyle(.secondary)
      Text("\(Int(value))")
        .font(Theme.number(44))
        .focusable()
        .digitalCrownRotation(
          $value, from: 1, through: 10, by: 1, sensitivity: .low,
          isContinuous: false, isHapticFeedbackEnabled: true)
      MainButton(title: Words.now.done, color: Theme.teal) { store.completeCardio(effort: Int(value)) }
      Button(Words.now.skip) { store.completeCardio(effort: nil) }
        .font(.footnote).buttonStyle(.plain).foregroundStyle(.secondary)
    }
  }
}

/// W11·c: time, distance, pace, average heart rate and time in each zone.
struct CardioSummaryScreen: View {
  @EnvironmentObject private var store: WatchStore
  let cardio: CardioFlow

  var body: some View {
    let end = cardio.startedAt.addingTimeInterval(
      TimeInterval(cardio.results.map(\.seconds).reduce(0, +)))
    ScrollView {
      VStack(alignment: .leading, spacing: 4) {
        Text(Words.now.cardioDone).font(.headline)
        row(Words.now.time, Display.clock(Int(cardio.elapsed(at: end))))
        if cardio.meters > 0 {
          row(Words.now.distance, Display.distance(cardio.meters))
          if let pace = CardioLive.pace(seconds: cardio.elapsed(at: end), meters: cardio.meters) {
            row(Words.now.pace, Display.pace(pace))
          }
        }
        row(Words.now.avgHeartRate, cardio.averageHeartRate.map { Words.now.bpm(bpm: "\($0)") } ?? "--")
        if cardio.zoneSeconds.contains(where: { $0 > 0 }) { zoneBars }
        MainButton(title: Words.now.done, color: Theme.teal) { store.closeCardioSummary() }
      }
    }
  }

  private func row(_ label: String, _ value: String) -> some View {
    HStack {
      Text(label).foregroundStyle(.secondary)
      Spacer()
      Text(value)
    }
    .font(.footnote)
  }

  private var zoneBars: some View {
    let longest = max(1, cardio.zoneSeconds.max() ?? 1)
    return VStack(alignment: .leading, spacing: 2) {
      ForEach(1...5, id: \.self) { zone in
        HStack(spacing: 4) {
          Text(Words.now.zoneShort(zone: "\(zone)")).font(.caption2).lineLimit(1).minimumScaleFactor(0.6)
            .frame(width: 20, alignment: .leading)
          GeometryReader { geometry in
            Capsule().fill(Theme.zoneColor(zone))
              .frame(
                width: max(2, geometry.size.width * CGFloat(cardio.zoneSeconds[zone - 1]) / CGFloat(longest)))
          }
          .frame(height: 6)
          Text(Words.now.minutesShort(count: "\(cardio.zoneSeconds[zone - 1] / 60)")).font(.caption2)
        }
      }
    }
  }
}
