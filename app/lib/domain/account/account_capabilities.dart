/// What the signed-in account may do on its server (ADR 0002), as the
/// server said. The app never works it out itself: a capability the server
/// has not named is not marked off.
class AccountCapabilities {
  const AccountCapabilities(this._granted);

  /// Read from `GET /v1/account/capabilities`; names the app does not know
  /// are kept, so a later one does not break this build.
  factory AccountCapabilities.fromJson(Map<String, Object?> json) {
    final list = json['capabilities'];
    return AccountCapabilities({
      if (list is List)
        for (final entry in list.whereType<Map<Object?, Object?>>())
          if (entry['name'] case final String name)
            name: entry['granted'] == true,
    });
  }

  final Map<String, bool> _granted;

  /// Whether the server said the account may not use [name] here.
  bool withholds(String name) => _granted[name] == false;
}

/// The capability names the app acts on.
abstract final class Capability {
  static const sync = 'sync';
  static const coach = 'coach';
  static const publish = 'publish';
}
