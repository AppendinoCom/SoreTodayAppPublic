import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // flutter_local_notifications: FlutterAppDelegate hands notification
    // callbacks to the plugin, so a reminder also shows with the app open.
    UNUserNotificationCenter.current().delegate = self
    // The Apple Watch link listens from launch: the watch may wake the app
    // in the background to deliver events.
    PhoneWatchLink.shared.activate()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PhoneWatchLink") {
      PhoneWatchLink.shared.attach(messenger: registrar.messenger())
    }
    // The automatic backup's folder (lib/data/auto_backup/).
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "BackupFolder") {
      BackupFolder.shared.attach(messenger: registrar.messenger())
    }
    // The rest timer's countdown on the lock screen
    // (lib/data/live_activity/live_activity_channel.dart).
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "LiveActivityRest") {
      let channel = FlutterMethodChannel(
        name: "soretoday/live_activity", binaryMessenger: registrar.messenger())
      channel.setMethodCallHandler { call, result in
        if call.method == "rest" {
          PhoneWatchLink.shared.onRest?(call.arguments as? String)
          result(nil)
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }
}
