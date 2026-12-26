import Foundation

/// A way an event of the watch travels to the phone.
public enum EventChannel: Equatable {
  /// The mirrored workout session: fast and it wakes the phone app, but
  /// best effort. Data sent while the phone holds no copy of the session
  /// (its app was ended and started again, the copy disconnected) is lost.
  case mirror
  /// WatchConnectivity: a message while the phone app runs, else
  /// `transferUserInfo`, which the system keeps until the phone takes it.
  case connectivity
}

/// Over which channels an event goes (docs/watch/protocol.md, "Events").
/// Every event goes over WatchConnectivity, so none is lost; the mirror,
/// when it is up, carries it first and faster. The phone drops the second
/// copy by the event's id.
public enum EventDelivery {
  public static func channels(mirrorUp: Bool) -> [EventChannel] {
    mirrorUp ? [.mirror, .connectivity] : [.connectivity]
  }
}
