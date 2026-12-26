import Foundation
import SwiftUI
import WidgetKit
import WatchKit

/// The watch app's state: the phone's latest view, the workout flow on top
/// of it (WatchCore), the Health session and the rest timer's haptics.
/// Views read it and call its actions; the logic lives in `WorkoutFlow`.
@MainActor
final class WatchStore: ObservableObject {
  static let shared = WatchStore()

  @Published private(set) var today: TodayView? {
    didSet { publishComplication() }
  }
  @Published private(set) var flow: WorkoutFlow? {
    didSet { publishComplication() }
  }
  @Published private(set) var phoneSeen = false
  @Published private(set) var isStarting = false
  /// Today's day laid out whole by the phone, to start alone (W15).
  @Published private(set) var preview: WorkoutView?
  /// Whether the iPhone is in reach (WatchConnectivity): Start alone (W15).
  @Published private(set) var phoneReachable = false
  /// Whether the phone app answers: the workout screen's hint.
  @Published var contact = PhoneContact()
  var lastAsked: Date?
  var phoneConnected: Bool { contact.isConnected }
  /// A workout this watch started alone, until the phone has it.
  private(set) var localWorkoutId: String?
  /// The workout ended on the watch or the phone; the summary stays up
  /// until Save.
  @Published private(set) var finishedFlow: WorkoutFlow?
  let health = HealthSession()
  /// The cardio session running (W12), its full-screen card and, when it
  /// ended, what it came to (W11·c) until Done.
  /// The workout page shown (`WorkoutPagesView`, `CardioPages`).
  @Published var page = WorkoutPage.main
  @Published var cardio: CardioFlow?
  @Published var cardioCard: String?
  /// The card's second line and the segment kind it is coloured by (a
  /// change of phase, the countdown to one); `nil` for a plain card.
  @Published var cardioCardDetail: String?
  @Published var cardioCardKind: String?
  @Published var cardioSummary: CardioFlow?
  @Published var asksCardioEffort = false
  /// A strap's reading the phone forwards, and when it came.
  @Published var strap: (bpm: Int, name: String, at: Date)?
  var cardioKey: String?
  var cardioTimer: Timer?
  var cardTimer: Timer?
  /// A change of phase still asking to be noticed (`WatchStoreAlert`).
  @Published var phaseAlert: PhaseAlert?
  var alertTimer: Timer?
  var liveTick = 0
  /// Paces the watch's own heart rate sent to the phone.
  var heartFeed = HeartFeed()

  let link = PhoneLink()
  private var restTimers: [Timer] = []
  private var activated = false
  /// Drops late copies of older states (docs/watch/protocol.md).
  private var gate = StateGate()
  /// The phone's latest state taken, for a session recovered later.
  private(set) var lastState: PhoneState?
  /// The language of the texts, for the views to be drawn anew in.
  @Published private(set) var language = Words.now.language
  /// "Still going?" (a workout gone quiet): shown, and when it may be.
  @Published var asksIfStillGoing = false
  var quiet = QuietWorkout(lastSign: Date())
  var quietTimer: Timer?
  /// Workouts the lifter stopped following on the watch, and the phone's
  /// open one among them, which Start takes up again.
  var stoppedIds = Set(UserDefaults.standard.stringArray(forKey: "stoppedWorkouts") ?? [])
  @Published var heldWorkout: WorkoutView?
  var now: () -> Date = Date.init

  func activate() {
    guard !activated else { return }
    activated = true
    link.onState = { [weak self] json in self?.receive(json) }
    link.onReachability = { [weak self] reachable in
      self?.phoneReachable = reachable
      self?.contact.reach(reachable)
      if reachable {
        self?.reconcileWithPhone()
        self?.askPhone()
      }
    }
    loadSnapshot()
    link.mirror = { [health] payload in await health.sendToPhone(payload) }
    health.onPhone = { [link] payload in link.receiveMirrored(payload) }
    health.onHeartRate = { [weak self] bpm in self?.sendHeart(bpm) }
    link.onControl = { [weak self] control in self?.control(control) }
    link.onStrap = { [weak self] bpm, name in self?.strap = (bpm, name, Date()) }
    link.activate()
    startQuietChecks()
    #if DEBUG
      DebugDriver.startIfAsked(self)
    #endif
  }

  // MARK: From the phone

  /// Takes a state from the phone, the source of truth: the watch follows
  /// its workout, opens a new one, or ends its own when the phone has none
  /// open. A state older than the last one taken is dropped.
  func receive(_ json: String) {
    guard let phone = PhoneState.decode(json) else { return }
    contact.heard(at: now())
    guard gate.admits(phone) else { return }
    if Words.keep(phone.language) { language = Words.now.language }
    quiet.sign(at: now())
    lastState = phone
    let state = phone.hiding(stoppedIds)
    // Stopped here, or an old one only opened on the phone: Start offers
    // to follow it. One just started there opens below (W16).
    heldWorkout =
      phone.workout.flatMap { stoppedIds.contains($0.id) && !$0.finished ? $0 : nil }
      ?? (flow == nil ? state.waitingWorkout(at: now()) : nil)
    phoneSeen = true
    today = state.today
    if PhoneSnapshot.keep(json, at: Self.snapshotURL) { preview = state.preview }
    if keepsLocalWorkout(over: state) { return }
    // Start on the watch asked for this workout: it opens even untouched.
    let asked = isStarting
    isStarting = false
    if let ending = recoveredEnding(by: state) {
      if let view = state.workout, !view.finished {
        open(view, replacing: ending)
      } else {
        Task { await closeHealth(ending) }
      }
      return
    }
    switch WorkoutFlow.reconcile(flow, with: state, asked: asked, now: now()) {
    case .idle: break
    case .follow(let view): follow(view)
    case .open(let view, let ending): open(view, replacing: ending)
    case .end(let ending): end(ending)
    }
    syncCardio()
  }

  /// Applies the phone's latest state again: on waking and when the phone
  /// comes into reach, in case a message was missed.
  func reconcileWithPhone() {
    if let json = link.latestState { receive(json) }
    // Wakes the phone app when it was swiped away; it answers with its state.
    if flow != nil || health.isRunning { link.ping() }
  }

  /// A Health session runs with no workout on the watch (recovered after
  /// a crash or a restart): `nil` when it goes on with the phone's open
  /// workout of that id (or there is none), else how it ends.
  func recoveredEnding(by state: PhoneState) -> WorkoutEnding? {
    guard flow == nil, finishedFlow == nil, cardio == nil, health.isRunning,
      let sessionId = health.workoutId
    else { return nil }
    return state.ending(ofSession: sessionId)
  }

  /// After watchOS handed back a running session: the phone's last state
  /// decides at once; with none, "Still going?" asks shortly.
  func recoverHealth() async {
    guard await health.recover() else { return }
    quiet.sign(at: now())
    let state = lastState?.hiding(stoppedIds)
    if let state, let ending = recoveredEnding(by: state) {
      await closeHealth(ending)
    } else if let view = state?.workout, !view.finished, flow == nil {
      open(view, replacing: nil)
    }
    reconcileWithPhone()
  }

  /// Start on a workout the lifter had stopped following here: the watch
  /// follows the phone's workout again.
  func resumeHeld() {
    guard let held = heldWorkout else { return }
    stoppedIds.remove(held.id)
    saveStopped()
    heldWorkout = nil
    open(held, replacing: nil)
  }

  func saveStopped() {
    UserDefaults.standard.set(Array(stoppedIds.suffix(20)), forKey: "stoppedWorkouts")
  }

  private func follow(_ view: WorkoutView) {
    guard var flow else { return }
    let before = flow.phase
    if flow.isStartedOver(by: view) {
      // Reset on the phone: the workout starts over where the phone is.
      cancelRestTimers()
      flow = WorkoutFlow(view: view)
      flow.followPhoneRest(now: now())
    } else {
      flow.update(view, now: now())
    }
    self.flow = flow
    // The phone said the rest is over a moment before the watch's own
    // timer: the end is felt all the same. A rest skipped is not.
    if case .rest(let endsAt, _) = before, !flow.phase.isRest,
      RestCue.ranOut(endsAt: endsAt, now: now())
    {
      play(.end)
    }
    scheduleRestHaptics()
  }

  private func open(_ view: WorkoutView, replacing ending: WorkoutEnding?) {
    dropCardio()
    cancelRestTimers()
    finishedFlow = nil
    heldWorkout = nil
    var opened = WorkoutFlow(view: view)
    // A rest running on the phone shows at once.
    opened.followPhoneRest(now: now())
    flow = opened
    Task {
      if let ending { await closeHealth(ending) }
      startHealth(for: view.id)
    }
    scheduleRestHaptics()
  }

  private func end(_ ending: WorkoutEnding) {
    guard let flow else { return }
    if ending == .finished {
      // On the summary already (End on the watch): Save finishes it.
      if finishedFlow == nil { endedOnPhone(flow) }
      return
    }
    dropCardio()
    cancelRestTimers()
    self.flow = nil
    finishedFlow = nil
    Task { await closeHealth(ending) }
  }

  /// Ends the Health session of a workout the phone ended: kept when it
  /// was trained, dropped when the phone threw the workout away.
  func closeHealth(_ ending: WorkoutEnding) async {
    guard health.isRunning else { return }
    switch ending {
    case .finished, .setAside(keepsHealth: true): _ = await health.finish(at: now())
    case .discarded, .setAside(keepsHealth: false): health.discard()
    }
  }

  /// The iPhone opened the watch app for a workout it started (W16). The
  /// workout itself arrives with the phone's next state.
  func startedOnPhone() {
    activate()
    isStarting = true
  }

  private func endedOnPhone(_ flow: WorkoutFlow) {
    // A session still running is logged first, with its heart rate.
    if var running = cardio {
      running.end(now: now())
      cardio = running
      completeCardio(effort: nil)
    }
    let done = self.flow ?? flow
    dropCardio()
    cancelRestTimers()
    finishedFlow = done
    self.flow = nil
    Task { _ = await health.finish(at: now()) }
  }

  // MARK: Start (W1, W2)

  func requestStart() {
    if heldWorkout != nil { return resumeHeld() }
    if !link.isReachable, let preview {
      return startAlone(from: preview)
    }
    isStarting = true
    send(.startRequested(at: now()))
  }

  // Setters for the extensions in other files.
  func setToday(_ value: TodayView?) { today = value }
  func setPreview(_ value: WorkoutView?) { preview = value }
  func setFlow(_ value: WorkoutFlow?) {
    finishedFlow = nil
    flow = value
  }
  func markLocal(_ id: String?) { localWorkoutId = id }
  func startHealthAlone(for workoutId: String) { startHealth(for: workoutId) }

  private func startHealth(for workoutId: String) {
    #if DEBUG
      // The simulator walkthrough cannot answer the Health permission sheet.
      if ProcessInfo.processInfo.environment["WATCH_NO_HEALTH"] != nil { return }
    #endif
    // A workout that opens with cardio starts Health with that activity.
    if flow?.isOnCardio == true { return }
    Task {
      guard await health.start(workoutId: workoutId) else { return }
      // Ended (thrown away on the phone) while the session was starting.
      guard WorkoutFlow.keepsStartedSession(flow, workoutId: workoutId) else {
        return health.discard()
      }
      send(.sessionStarted(workoutId, at: now()))
    }
  }

  // MARK: The set screen (W3)

  /// Done on the set screen: opens the finish step (W3·f), or logs a set
  /// that has no wheels (by time, by distance) at once.
  func done() {
    mutate { $0.finish(now: now()) }
    if flow?.phase == .finish {
      WKInterfaceDevice.current().play(.click)
    } else {
      logged()
    }
  }

  /// OK on the finish step: logs what the wheels say and moves on.
  func confirmFinish() {
    mutate { $0.done(now: now()) }
    logged()
  }

  private func logged() {
    WKInterfaceDevice.current().play(.success)
    scheduleRestHaptics()
  }

  func skipSet() { mutate { $0.skipSet(now: now()) } }

  /// One tap on Suggested or Last time: what this exercise starts from.
  func chooseStart(_ source: StartSource) {
    mutate { $0.chooseStart(source, now: now()) }
    WKInterfaceDevice.current().play(.click)
  }

  /// "Entered on phone" set aside for the suggestion or last time, and
  /// back: only on the watch, the phone's row keeps what was typed.
  func setEnteredAside() {
    change { $0.setEnteredAside() }
    WKInterfaceDevice.current().play(.click)
  }

  func useEntered() {
    change { $0.useEntered() }
    WKInterfaceDevice.current().play(.click)
  }

  func focusWheel(_ focus: CrownFocus) { change { $0.focusWheel(focus) } }
  func pickReps(_ reps: Int) { change { $0.pickReps(reps) } }
  func pickWeight(_ kg: Double) { change { $0.pickWeight(kg) } }
  func pickChoice(_ label: String) { change { $0.pickChoice(label) } }
  func cancelFinish() { change { $0.cancelFinish() } }

  /// A change on the watch that the phone does not hear of.
  private func change(_ body: (inout WorkoutFlow) -> Void) {
    mutate {
      body(&$0)
      return nil
    }
  }

  // MARK: Rest (W5) and next exercise (W8)

  func endRest() {
    cancelRestTimers()
    mutate {
      $0.endRest()
      return nil
    }
  }

  func startNextExercise() {
    mutate {
      $0.startNextExercise()
      return nil
    }
  }

  /// Skip on the rest: the phone's rest is skipped too.
  func skipRest() {
    cancelRestTimers()
    mutate { $0.skipRest(now: now()) }
  }

  /// The wrist's cues of the rest on screen, however it was started (Done
  /// here, a set or the Rest button on the phone): a tap 10 s before the
  /// end, and a strong double at the end, so the end is felt even with
  /// the phone silent or locked. The strength workout's Health session
  /// keeps the app running, so the timers fire with the wrist down too.
  func scheduleRestHaptics() {
    cancelRestTimers()
    guard case .rest(let endsAt, _) = flow?.phase else { return }
    for (cue, after) in RestCue.plan(endsAt: endsAt, now: now()) {
      restTimers.append(
        Timer.scheduledTimer(withTimeInterval: after, repeats: false) { [weak self] _ in
          Task { @MainActor in
            self?.play(cue)
            if cue == .end { self?.endRest() }
          }
        })
    }
  }

  func play(_ cue: RestCue) {
    let device = WKInterfaceDevice.current()
    switch cue {
    case .soon: device.play(.click)
    case .end:
      device.play(.notification)
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { device.play(.notification) }
    }
  }

  func cancelRestTimers() {
    restTimers.forEach { $0.invalidate() }
    restTimers = []
  }

  // MARK: Finish (W11)

  /// The workout is over: shows the summary; Save ends it.
  func showSummary() {
    guard let flow else { return }
    finishedFlow = flow
  }

  func resume() { finishedFlow = nil }

  /// Saves to Health (once, here) and tells the phone the workout is done.
  func save() {
    guard let done = finishedFlow ?? flow else { return }
    let endedOnPhone = flow == nil
    flow = nil
    localWorkoutId = nil
    cancelRestTimers()
    Task {
      let saved = health.isRunning ? await health.finish(at: now()) : false
      if !endedOnPhone {
        send(.workoutFinished(done.view.id, healthSaved: saved, at: now()))
      }
      finishedFlow = nil
    }
  }

  // MARK: Plumbing

  /// Hands the complications (W14) what they show, and reloads them when
  /// it changed.
  private func publishComplication() {
    let snapshot = ComplicationSnapshot.of(flow: flow, today: today)
    if snapshot.save(to: UserDefaults(suiteName: ComplicationSnapshot.appGroup)) {
      WidgetCenter.shared.reloadAllTimelines()
    }
  }

  /// Changes the flow; sends the events the change returns.
  func mutateAll(_ change: (inout WorkoutFlow) -> [WatchEvent]) {
    guard var flow else { return }
    quiet.sign(at: now())
    let events = change(&flow)
    self.flow = flow
    events.forEach(send)
  }

  func mutate(_ change: (inout WorkoutFlow) -> WatchEvent?) {
    guard var flow else { return }
    quiet.sign(at: now())
    let event = change(&flow)
    self.flow = flow
    if let event { send(event) }
  }

  func send(_ event: WatchEvent) { link.send(event.json()) }
}
