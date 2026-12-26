import Foundation

/// The end of a work phase felt until it is noticed (`PhaseAlert`): the
/// strong pattern every 1.5 s and the next phase's card on screen, until a
/// turn of the Digital Crown, a tap or a double tap, or 20 s. The session's
/// clock runs on meanwhile. The workout session keeps the app running with
/// the screen off, so the timer and the haptics go on there too.
extension WatchStore {
  /// Starts asking to notice the change to the segment at [index].
  func startPhaseAlert(at index: Int) {
    phaseAlert = PhaseAlert(index: index, at: now())
    alertTimer?.invalidate()
    alertTimer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
      Task { @MainActor in self?.alertTick() }
    }
  }

  /// The lifter noticed: the haptics stop and the card goes.
  func acknowledgePhase() {
    guard phaseAlert != nil else { return }
    stopPhaseAlert()
    hideCard()
  }

  /// The app left the screen. A press of the Crown always goes to the
  /// system, which shows the watch face, but the lifter did notice. A
  /// lowered wrist does not come here: the workout session keeps the app on
  /// screen, only inactive.
  func leftScreen() { acknowledgePhase() }

  func stopPhaseAlert() {
    alertTimer?.invalidate()
    alertTimer = nil
    phaseAlert = nil
  }

  private func alertTick() {
    guard var alert = phaseAlert else { return stopPhaseAlert() }
    let at = now()
    guard alert.isActive(at: at) else {
      stopPhaseAlert()
      return hideCard()
    }
    if alert.isDue(at: at), phaseHaptics { play(PhaseHaptics.change) }
    phaseAlert = alert
  }

  private func hideCard() {
    cardTimer?.invalidate()
    cardTimer = nil
    cardioCard = nil
    cardioCardDetail = nil
    cardioCardKind = nil
  }
}
