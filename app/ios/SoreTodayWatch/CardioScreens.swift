import SwiftUI

/// W12: the cardio session's pages. Swipe right: controls; the middle:
/// the zone page, with the segment, distance and pace below it (Crown or
/// swipe up); swipe left: the segment list.
struct CardioPages: View {
  @EnvironmentObject private var store: WatchStore
  @Environment(\.scenePhase) private var scenePhase
  @Environment(\.isLuminanceReduced) private var dimmed
  let cardio: CardioFlow

  var body: some View {
    ZStack {
      TabView(selection: $store.page) {
        CardioControls(cardio: cardio).tag(WorkoutPage.detail)
        CardioMain(cardio: cardio).tag(WorkoutPage.main)
        CardioDetailsPage(cardio: cardio).tag(WorkoutPage.stats)
        MediaPage().tag(WorkoutPage.media)
      }
      .tabViewStyle(.page(indexDisplayMode: .automatic))
      if let card = store.cardioCard {
        if store.phaseAlert != nil {
          PhaseAlertCard(text: card, detail: store.cardioCardDetail, kind: store.cardioCardKind)
        } else {
          CardioCard(text: card, detail: store.cardioCardDetail, kind: store.cardioCardKind)
        }
      }
    }
    // A new segment, a pause or a resume, the wrist raised: back to the
    // heart rate.
    .onChange(of: MainMoment(cardio: cardio)) { before, after in
      if MainMoment.returnsToMain(from: before, to: after) { store.page = .main }
    }
    .onChange(of: scenePhase) { _, phase in if phase == .active { store.page = .main } }
    .onChange(of: dimmed) { _, isDimmed in if !isDimmed { store.page = .main } }
    .onAppear { store.page = .main }
  }
}

/// The full-screen card: a zone alert in a line; a change of phase as the
/// phase's name very large on its colour with its length under it; the
/// countdown to one as the second, large, with the phase coming.
struct CardioCard: View {
  let text: String
  var detail: String? = nil
  var kind: String? = nil

  var body: some View {
    Group {
      if let detail {
        VStack(spacing: 2) {
          if Int(text) != nil {
            Text(detail).font(.headline)
            Text(text).font(.system(size: 72, weight: .heavy, design: .rounded))
          } else {
            Text(text)
              .font(.system(size: 34, weight: .heavy, design: .rounded))
              .minimumScaleFactor(0.5)
              .lineLimit(1)
            Text(detail).font(.headline)
          }
        }
        .padding(.horizontal, 6)
      } else {
        Text(text).font(.title3.bold())
      }
    }
    .multilineTextAlignment(.center)
    .foregroundStyle(.white)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(kind.map(Theme.segmentColor) ?? Theme.teal)
    .transition(.opacity)
  }
}

/// The end of a work phase that asks to be noticed (`PhaseAlert`): the card
/// in the next phase's colour, `REST 0:30` and `Round 4 of 7`, until a turn
/// of the Digital Crown, a tap or a double tap (the card is the screen's
/// main button). The Crown's press goes to the system and cannot be caught;
/// it leaves the app, which stops the haptics too (`leftScreen`).
struct PhaseAlertCard: View {
  @EnvironmentObject private var store: WatchStore
  let text: String
  var detail: String? = nil
  var kind: String? = nil
  @State private var crown = 0.0
  @FocusState private var focused: Bool

  var body: some View {
    Button { store.acknowledgePhase() } label: {
      VStack(spacing: 4) {
        Text(text)
          .font(.system(size: 34, weight: .heavy, design: .rounded))
          .minimumScaleFactor(0.5)
          .lineLimit(1)
        if let detail { Text(detail).font(.headline) }
        Text(Words.now.stopAlert).font(.footnote).opacity(0.8).padding(.top, 6)
      }
      .padding(.horizontal, 6)
      .multilineTextAlignment(.center)
      .foregroundStyle(.white)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(kind.map(Theme.segmentColor) ?? Theme.teal)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .modifier(PrimaryAction())
    .focusable()
    .focused($focused)
    .digitalCrownRotation($crown)
    .onChange(of: crown) { _, _ in store.acknowledgePhase() }
    .onAppear { focused = true }
    .ignoresSafeArea()
    .transition(.opacity)
  }
}

/// W12 main page (the middle one), built around heart-rate zones like the phone's live
/// view: the heart rate large, the five zone blocks with the current one
/// lit, time in that zone and the session's time; Next segment for one
/// that does not end by itself. Below (Crown or swipe up): the segment,
/// distance and pace.
struct CardioMain: View {
  @EnvironmentObject private var store: WatchStore
  @Environment(\.isLuminanceReduced) private var dimmed
  let cardio: CardioFlow

  var body: some View {
    TimelineView(.periodic(from: .now, by: 1)) { context in
      let zone = cardio.currentZone
      let color = zone.map(Theme.zoneColor) ?? .secondary
      VStack(alignment: .leading, spacing: 3) {
        HStack(spacing: 4) {
          Image(systemName: "heart.fill").foregroundStyle(color)
          Text(Words.now.heartRate).foregroundStyle(.secondary)
          Spacer()
          if cardio.isPaused {
            Text(Words.now.upper(Words.now.paused)).fontWeight(.semibold).foregroundStyle(Theme.amber)
          }
        }
        .font(.footnote)
        // Clear of the page dots at the top trailing edge.
        .padding(.trailing, 12)
        HStack(alignment: .firstTextBaseline, spacing: 3) {
          Text(cardio.heartRate.map(String.init) ?? "--")
            .font(.system(size: 50, weight: .bold, design: .rounded).monospacedDigit())
            .foregroundStyle(cardio.heartRate == nil ? .secondary : .primary)
            .minimumScaleFactor(0.7)
            .lineLimit(1)
          Text(Words.now.beats).font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
        }
        if let target = cardio.guidedTarget {
          GuidedTargetLine(
            target: target, bpm: cardio.heartRate,
            title: cardio.current?.title ?? "",
            left: cardio.timeLeft(at: context.date))
        }
        if let zones = cardio.zones, !dimmed {
          ZoneBlocks(zones: zones, bpm: cardio.heartRate)
        }
        HStack(alignment: .top) {
          WatchStat(
            value: cardio.secondsInCurrentZone.map(Display.clock) ?? "--",
            label: Words.now.timeInZone, color: zone == nil ? .primary : color)
          Spacer()
          WatchStat(
            value: Display.clock(Int(cardio.elapsed(at: context.date))),
            label: Words.now.elapsed,
            color: cardio.isPaused ? .secondary : Theme.tealText, alignment: .trailing)
        }
        if cardio.current?.isTimed == false, cardio.segments.count > 1, !dimmed {
          MainButton(title: Words.now.nextSegment, color: Theme.teal) { store.nextSegment() }
        }
      }
    }
  }
}

/// Swipe left from the main page: the segment and what is left of it,
/// distance, pace, the average heart rate, the target, and the time in
/// each zone; only what has data.
struct CardioDetailsPage: View {
  let cardio: CardioFlow

  var body: some View {
    TimelineView(.periodic(from: .now, by: 1)) { context in
      ScrollView {
      VStack(alignment: .leading, spacing: 3) {
        band
        row(Words.now.left, left(at: context.date))
        if cardio.meters > 0 { row(Words.now.distance, Display.distance(cardio.meters)) }
        if let pace = CardioLive.pace(seconds: cardio.elapsed(at: context.date), meters: cardio.meters) {
          row(Words.now.pace, Display.pace(pace))
        }
        if let average = cardio.averageHeartRate { row(Words.now.avgHeartRate, Words.now.bpm(bpm: "\(average)")) }
        if let target { row(Words.now.target, target) }
        if cardio.zones != nil, cardio.zoneSeconds.contains(where: { $0 > 0 }) {
          ZoneTimes(seconds: cardio.zoneSeconds, current: cardio.currentZone)
        }
      }
      }
    }
  }

  private var band: some View {
    let segment = cardio.current
    return HStack {
      Text(segment?.title ?? Words.now.done).font(.footnote.bold())
      Spacer()
      Text("\(min(cardio.index + 1, cardio.segments.count))/\(cardio.segments.count)")
        .font(.caption2)
    }
    .padding(.horizontal, 6).padding(.vertical, 2)
    .background(Theme.segmentColor(segment?.kind), in: Capsule())
  }

  private func row(_ label: String, _ value: String) -> some View {
    HStack {
      Text(label).foregroundStyle(.secondary)
      Spacer()
      Text(value).font(Theme.number(15))
    }
    .font(.footnote)
  }

  private func left(at now: Date) -> String {
    if let left = cardio.timeLeft(at: now) { return Display.clock(left) }
    if let meters = cardio.metersLeft { return Display.distance(meters) }
    return "--"
  }

  private var target: String? {
    guard let segment = cardio.current else { return nil }
    var parts: [String] = []
    if let zone = segment.zone { parts.append(Words.now.zone(zone: "\(zone)")) }
    if let from = segment.paceFrom, let to = segment.paceTo {
      parts.append("\(Display.pace(from))–\(Display.pace(to))")
    }
    return parts.isEmpty ? nil : parts.joined(separator: " · ")
  }
}

/// The session's plan: the segments, done, current and upcoming.
struct SegmentRows: View {
  let cardio: CardioFlow

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(Words.now.plan).font(.footnote).foregroundStyle(.secondary)
      ForEach(Array(cardio.segments.enumerated()), id: \.offset) { i, segment in
        HStack {
          Circle().fill(Theme.segmentColor(segment.kind)).frame(width: 8, height: 8)
          Text(segment.title)
          Spacer()
          Text(segment.seconds.map { Display.clock($0) } ?? segment.meters.map(Display.distance) ?? "")
            .font(.caption2)
        }
        .opacity(i < cardio.index ? 0.4 : 1)
        .fontWeight(i == cardio.index ? .bold : .regular)
      }
    }
  }
}

/// The time spent in each zone so far, the current one marked.
struct ZoneTimes: View {
  let seconds: [Int]
  let current: Int?

  var body: some View {
    VStack(alignment: .leading, spacing: 2) {
      ForEach(Array(seconds.enumerated()), id: \.offset) { i, time in
        HStack {
          RoundedRectangle(cornerRadius: 2).fill(Theme.zoneColor(i + 1)).frame(width: 6, height: 12)
          Text(Words.now.zone(zone: "\(i + 1)")).fontWeight(current == i + 1 ? .bold : .regular)
          Spacer()
          Text(Display.clock(time)).font(Theme.number(14))
        }
        .font(.footnote)
      }
    }
    .padding(.top, 4)
  }
}

/// Swipe right from the main page: Pause, End, water lock, next
/// segment, zone alerts; a guided session's plan under them.
struct CardioControls: View {
  @EnvironmentObject private var store: WatchStore
  let cardio: CardioFlow

  var body: some View {
    ScrollView {
      VStack(spacing: 6) {
        if cardio.isPaused {
          Button(Words.now.resume) { store.resumeCardio() }.tint(Theme.teal)
        } else {
          Button(Words.now.pause) { store.pauseCardio() }
        }
        Button(Words.now.nextSegment) { store.nextSegment() }
        Button(Words.now.lockWater) { WKInterfaceDevice.current().enableWaterLock() }
        Toggle(
          Words.now.zoneAlerts,
          isOn: Binding(get: { cardio.alertsOn }, set: { store.setZoneAlerts($0) }))
        Button(Words.now.end, role: .destructive) { store.endCardio() }
        if cardio.segments.count > 1 { SegmentRows(cardio: cardio).padding(.top, 6) }
      }
    }
  }
}
