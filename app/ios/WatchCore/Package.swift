// swift-tools-version:5.9
// The Apple Watch app's model and protocol, free of SwiftUI and HealthKit,
// so that `swift test` checks them on the Mac. The watch target compiles
// these same sources (see tool/watch/add_watch_target.rb).
import PackageDescription

let package = Package(
  name: "WatchCore",
  platforms: [.macOS(.v13), .watchOS(.v10), .iOS(.v15)],
  products: [.library(name: "WatchCore", targets: ["WatchCore"])],
  targets: [
    .target(name: "WatchCore"),
    .testTarget(name: "WatchCoreTests", dependencies: ["WatchCore"]),
  ]
)
