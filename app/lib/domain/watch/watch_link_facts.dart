/// What the phone knows of the Apple Watch link at one moment, as the
/// native layer reports it (`linkStatus`, docs/watch/protocol.md,
/// "What is connected"). WatchConnectivity's own flags, nothing measured:
/// there is no link quality behind any of it.
class WatchLinkFacts {
  const WatchLinkFacts({
    this.isSupported = false,
    this.isActivated = false,
    this.isPaired = false,
    this.isAppInstalled = false,
    this.isReachable = false,
    this.isMirrored = false,
    this.heardAt,
  });

  factory WatchLinkFacts.fromJson(Map<String, Object?> json) => WatchLinkFacts(
    isSupported: json['supported'] == true,
    isActivated: json['activated'] == true,
    isPaired: json['paired'] == true,
    isAppInstalled: json['installed'] == true,
    isReachable: json['reachable'] == true,
    isMirrored: json['mirrored'] == true,
    heardAt: DateTime.tryParse(json['heardAt'] as String? ?? ''),
  );

  /// The phone can talk to a watch at all (an iPhone).
  final bool isSupported;

  /// The link is up; before that nothing else is known.
  final bool isActivated;

  /// An Apple Watch is paired with this iPhone.
  final bool isPaired;

  /// This app's watch app is on it.
  final bool isAppInstalled;

  /// The watch app runs and a message reaches it now.
  final bool isReachable;

  /// The watch's workout session is mirrored to this phone (iOS 17+): the
  /// watch runs the workout.
  final bool isMirrored;

  /// When anything last came from the watch since the app started.
  final DateTime? heardAt;
}
