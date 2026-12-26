import HealthKit
import SwiftUI
import WatchKit

@main
struct SoreTodayWatchApp: App {
  @WKApplicationDelegateAdaptor private var delegate: WatchAppDelegate
  @Environment(\.scenePhase) private var scenePhase

  var body: some Scene {
    WindowGroup {
      RootView().environmentObject(WatchStore.shared)
    }
    .onChange(of: scenePhase) { _, phase in
      // On wake the phone's latest state wins over what was on screen.
      if phase == .active {
        WatchStore.shared.reconcileWithPhone()
        WatchStore.shared.checkQuiet()
      }
      if phase == .background { WatchStore.shared.leftScreen() }
    }
  }
}

/// Receives the workout the iPhone starts with `startWatchApp` (W16).
final class WatchAppDelegate: NSObject, WKApplicationDelegate {
  func applicationDidFinishLaunching() {
    Task { @MainActor in WatchStore.shared.activate() }
  }

  /// After a crash or a restart with a workout session running: take it
  /// back, then let the phone's state decide whether it goes on.
  func handleActiveWorkoutRecovery() {
    Task { @MainActor in
      WatchStore.shared.activate()
      await WatchStore.shared.recoverHealth()
    }
  }

  func handle(_ workoutConfiguration: HKWorkoutConfiguration) {
    Task { @MainActor in WatchStore.shared.startedOnPhone() }
  }
}
