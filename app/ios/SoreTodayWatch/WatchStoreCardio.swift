import Foundation
import WatchKit

/// W12: a cardio exercise run as a session with segments, heart-rate
/// zones, alerts, the live feed for the phone (P1) and its own part in
/// Health (W12·t).
extension WatchStore {
  /// The heart rate to show and count and where it comes from: a strap
  /// the phone forwards when fresh, else the watch's own; the watch's own
  /// first when the lifter prefers it ([WatchHeart]).
  private var heart: (bpm: Int?, source: String) {
    WatchHeart.choose(
      own: health.heartRate, strap: strap, now: now(),
      prefersWatch: flow?.view.heartPrimary == "watch")
  }

  var displayHeartRate: Int? { heart.bpm }

  var heartSource: String { heart.source }

  /// Start on a cardio exercise, at [location] (`indoor`, `outdoor`,
  /// `pool` or `openWater`). [clock] is the phone's when the phone started
  /// it (or the watch app came back mid-session): the session joins it;
  /// else this is the start, and the phone is told.
  func startCardio(location: String, joining clock: CardioClock? = nil) {
    guard let flow, let key = flow.cursor?.exerciseKey, let info = flow.currentExercise?.cardio
    else { return }
    let segments = flow.cardioSegments(of: key)
    guard !segments.isEmpty else { return }
    UserDefaults.standard.set(location, forKey: "location.\(info.modality)")
    var session =
      clock.map { CardioFlow(segments: segments, zones: flow.view.heartZones, joining: $0, now: now()) }
      ?? CardioFlow(segments: segments, zones: flow.view.heartZones, now: now())
    session.alertsOn = flow.view.zoneAlerts ?? true
    cardio = session
    cardioKey = key
    if clock == nil { sendControl("start") }
    let kind = SessionKind.cardio(
      activity: info.activity, location: location, poolLength: info.poolLength)
    switchHealth(to: kind, card: Words.now.startingNow(name: flow.currentExercise?.name ?? Words.now.cardio))
    if kind.isSwim { WKInterfaceDevice.current().enableWaterLock() }
    if session.isPaused { health.pause() }
    cardioTimer?.invalidate()
    cardioTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
      Task { @MainActor in self?.tick() }
    }
    show(card: segmentCard(session))
  }

  /// Follows the phone's clock of the cardio exercise (protocol `clock`):
  /// starts the session when the phone started it, and takes its pauses,
  /// segments and end. Called on every state.
  func syncCardio() {
    guard let flow else { return }
    let settling = cardioSummary != nil || asksCardioEffort
    switch flow.cardioSync(running: cardio == nil ? nil : cardioKey, settling: settling) {
    case .none:
      return
    case .start(let clock):
      if case .nextExercise = flow.phase { startNextExercise() }
      guard let info = self.flow?.currentExercise?.cardio else { return }
      startCardio(location: placeToStart(info), joining: clock)
    case .adopt(let clock):
      guard var running = cardio else { return }
      let cues = running.adopt(clock, now: now())
      cardio = running
      handle(cues, fromPhone: true)
    }
  }

  /// Where a session started from the phone runs: the place last chosen
  /// for an activity that asks, else the plan's.
  private func placeToStart(_ info: CardioView) -> String {
    guard info.location == "ask" else { return info.location }
    return lastLocation(for: info) ?? (info.activity == "swimming" ? "pool" : "outdoor")
  }

  /// The place last chosen for [modality], else what the plan says.
  func lastLocation(for info: CardioView) -> String? {
    UserDefaults.standard.string(forKey: "location.\(info.modality)")
  }

  func nextSegment(fromPhone: Bool = false) {
    guard var cardio else { return }
    let segment = cardio.phoneIndex
    let cues = cardio.next(now: now())
    self.cardio = cardio
    if !fromPhone { sendControl("next", segment: segment) }
    handle(cues)
  }

  func pauseCardio(fromPhone: Bool = false) {
    guard cardio?.isPaused == false else { return }
    cardio?.pause(now: now())
    health.pause()
    if !fromPhone { sendControl("pause") }
  }

  func resumeCardio(fromPhone: Bool = false) {
    guard cardio?.isPaused == true else { return }
    cardio?.resume(now: now())
    health.resume()
    if !fromPhone { sendControl("resume") }
  }

  func endCardio(fromPhone: Bool = false) {
    guard var cardio else { return }
    cardio.end(now: now())
    self.cardio = cardio
    if !fromPhone { sendControl("end") }
    finishCardio(asks: !fromPhone)
  }

  func setZoneAlerts(_ on: Bool) { cardio?.alertsOn = on }

  /// The phone ended the workout: the cardio session stops without
  /// logging, and its screens go.
  func dropCardio() {
    stopPhaseAlert()
    cardioTimer?.invalidate()
    cardioTimer = nil
    cardio = nil
    cardioKey = nil
    cardioSummary = nil
    asksCardioEffort = false
  }

  /// "How did it feel" (1–10), or none: logs the session.
  func completeCardio(effort: Int?) {
    guard let done = cardio else { return }
    asksCardioEffort = false
    mutateAll { $0.logCardio(done.results, effort: effort, now: now()) }
    cardioSummary = done
    cardio = nil
    cardioKey = nil
  }

  /// Done on the cardio summary: lifting goes on as a new strength part.
  func closeCardioSummary() {
    guard let done = cardioSummary else { return }
    cardioSummary = nil
    let hasLifting = flow?.view.exercises.contains { exercise in
      exercise.cardio == nil && !exercise.isClosed
        && exercise.sets.contains { set in
          !(flow?.isLogged(SetRef(exerciseKey: exercise.key, setType: set.type, index: set.index))
            ?? true)
        }
    } ?? false
    if hasLifting {
      let words = Words.now
      let km = String(format: "%.1f", locale: words.locale, done.meters / 1000)
      let saved = done.meters >= 100 ? words.savedKm(km: km) : words.saved
      switchHealth(to: .strength, card: saved)
    }
  }

  func control(_ action: String) {
    switch action {
    case "nextSegment": nextSegment(fromPhone: true)
    case "pause": pauseCardio(fromPhone: true)
    case "resume": resumeCardio(fromPhone: true)
    case "end": endCardio(fromPhone: true)
    default: break
    }
  }

  // MARK: Inside

  private func tick() {
    guard var cardio else { return }
    let cues = cardio.update(now: now(), heartRate: displayHeartRate, meters: health.meters)
    self.cardio = cardio
    handle(cues)
    liveTick += 1
    if liveTick % 2 == 0 { sendLive() }
  }

  private func handle(_ cues: [CardioCue], fromPhone: Bool = false) {
    for cue in cues {
      switch cue {
      case .segmentStarted:
        stopPhaseAlert()
        guard let cardio, let segment = cardio.current else { break }
        if phaseHaptics { play(PhaseHaptics.change) }
        let insists = phaseHaptics && cardio.endsWork(at: cardio.index)
        if insists { startPhaseAlert(at: cardio.index) }
        if phaseCues || insists {
          let card = cardio.phaseCard(at: cardio.index)
          show(
            card: card.title, detail: card.detail ?? segmentCard(cardio),
            kind: segment.kind, for: insists ? PhaseAlert.givesUpAfter : 3)
        } else {
          show(card: segmentCard(cardio))
        }
      case .segmentEnding(let left):
        if phaseHaptics { play(PhaseHaptics.countdown) }
        if phaseCues, let next = cardio.flatMap({ $0.index + 1 < $0.segments.count ? $0.segments[$0.index + 1] : nil }) {
          show(card: "\(left)", detail: Words.now.nextIn(phase: next.title), kind: next.kind, for: 1.2)
        }
      case .outOfZone(let above, let zone):
        WKInterfaceDevice.current().play(above ? .directionDown : .directionUp)
        WKInterfaceDevice.current().play(above ? .directionDown : .directionUp)
        if cardio?.guidedTarget?.hasZones == true {
          show(card: above ? Words.now.aboveRange : Words.now.belowRange)
        } else {
          show(card: above ? Words.now.aboveZone(zone: "\(zone)") : Words.now.belowZone(zone: "\(zone)"))
        }
      case .goalReached:
        WKInterfaceDevice.current().play(.success)
        show(card: Words.now.goalReached)
      case .pauseChanged(let paused):
        if paused { health.pause() } else { health.resume() }
        show(card: paused ? Words.now.pausedOnIphone : Words.now.resumed)
      case .finished:
        WKInterfaceDevice.current().play(.success)
        finishCardio(asks: !fromPhone)
      }
    }
  }

  /// The session is over: asks "How did it feel" when the activity asks
  /// and the lifter ended it here ([asks]), else logs it at once.
  private func finishCardio(asks: Bool = true) {
    stopPhaseAlert()
    cardioTimer?.invalidate()
    cardioTimer = nil
    sendLive()
    if asks, flow?.currentExercise?.cardio?.asksEffort ?? true {
      asksCardioEffort = true
    } else {
      completeCardio(effort: nil)
    }
  }

  private func segmentCard(_ cardio: CardioFlow) -> String {
    guard let segment = cardio.current else { return "" }
    let amount =
      segment.seconds.map { Display.clock($0) }
      ?? segment.meters.map { $0 >= 1000 ? Display.kilometers($0, "%.1f") : Display.distance($0) }
      ?? ""
    let place = Words.now.of(index: "\(cardio.index + 1)", count: "\(cardio.segments.count)")
    return "\(segment.title) \(amount) · \(place)"
  }

  func show(card: String, detail: String? = nil, kind: String? = nil, for seconds: Double = 2) {
    cardioCard = card
    cardioCardDetail = detail
    cardioCardKind = kind
    cardTimer?.invalidate()
    cardTimer = Timer.scheduledTimer(withTimeInterval: seconds, repeats: false) { [weak self] _ in
      Task { @MainActor in
        self?.cardioCard = nil
        self?.cardioCardDetail = nil
        self?.cardioCardKind = nil
      }
    }
  }

  var phaseHaptics: Bool { flow?.view.phaseHaptics ?? true }
  private var phaseCues: Bool { flow?.view.phaseCues ?? true }

  /// Plays [steps] one after another, each after its pause.
  func play(_ steps: [HapticStep]) {
    var delay = 0.0
    for step in steps {
      delay += step.after
      let type: WKHapticType =
        switch step.tap {
        case .notification: .notification
        case .start: .start
        case .click: .click
        }
      DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
        WKInterfaceDevice.current().play(type)
      }
    }
  }

  private func switchHealth(to kind: SessionKind, card: String) {
    show(card: card)
    #if DEBUG
      if ProcessInfo.processInfo.environment["WATCH_NO_HEALTH"] != nil { return }
    #endif
    guard let workoutId = flow?.view.id else { return }
    Task {
      if health.isRunning {
        _ = await health.switchTo(kind)
      } else if await health.start(workoutId: workoutId, kind: kind) {
        send(.sessionStarted(workoutId, at: now()))
      }
    }
  }

  /// Tells the phone what the lifter did to the session here, so its
  /// clock does the same at the same moment.
  private func sendControl(_ action: String, segment: Int? = nil) {
    guard let workoutId = flow?.view.id, let key = cardioKey else { return }
    send(.cardioControl(workoutId, key: key, action: action, segment: segment, at: now()))
  }

  /// The watch's own heart rate for the phone, in every part of the
  /// workout (strength too), so the phone can show it and count on it
  /// when the watch is the heart-rate source.
  func sendHeart(_ bpm: Int) {
    guard let workoutId = flow?.view.id, heartFeed.take(now: now()) else { return }
    link.sendLive(HeartLive(workoutId: workoutId, hr: bpm, now: now()).json(), key: "heart")
  }

  func sendLive() {
    guard let cardio, let workoutId = flow?.view.id else { return }
    let estimate = !health.kind.isOutdoors
    let live = CardioLive(
      flow: cardio, workoutId: workoutId, exerciseKey: cardioKey, source: heartSource,
      estimate: estimate, now: now())
    link.sendLive(live.json())
  }
}
