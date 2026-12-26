import 'server_instance.dart';

/// Where the lifter's data lives (ADR 0003): only on this phone, on the
/// server this build was made for, or on another Sore Today server.
enum DataHome { device, defaultServer, otherServer }

/// The lifter's choice as the phone keeps it. One server at a time.
class DataHomeChoice {
  const DataHomeChoice(this.home, {this.server, this.checkedAt});

  static const device = DataHomeChoice(DataHome.device);
  static const defaultServer = DataHomeChoice(DataHome.defaultServer);

  final DataHome home;

  /// The other server, as last read from it; only for
  /// [DataHome.otherServer].
  final ServerInstance? server;

  /// When [server] was last read from the server itself.
  final DateTime? checkedAt;

  Map<String, Object?> toJson() => {
    'home': home.name,
    if (server case final server?) 'server': server.toJson(),
    if (checkedAt case final at?) 'checked_at': at.toUtc().toIso8601String(),
  };

  /// The kept choice; `null` when there is none or it does not read as
  /// one, so the app goes on as a build without the choice did.
  static DataHomeChoice? fromJson(Object? json) {
    if (json is! Map) return null;
    final home = DataHome.values.where((h) => h.name == json['home']);
    if (home.isEmpty) return null;
    if (home.first != DataHome.otherServer) return DataHomeChoice(home.first);
    final server = ServerInstance.fromJson(json['server']);
    if (server == null) return null;
    final at = json['checked_at'];
    return DataHomeChoice(
      DataHome.otherServer,
      server: server,
      checkedAt: at is String ? DateTime.tryParse(at) : null,
    );
  }

  /// The same place to keep data: the other server counts by its address.
  bool sameAs(DataHomeChoice other) =>
      home == other.home &&
      (home != DataHome.otherServer || server?.api == other.server?.api);
}

/// The server a choice connects to: [buildDefault] for the server this
/// build was made for (`null` in a build without one), nothing for this
/// device only.
ServerInstance? serverOf(DataHomeChoice choice, ServerInstance? buildDefault) =>
    switch (choice.home) {
      DataHome.device => null,
      DataHome.defaultServer => buildDefault,
      DataHome.otherServer => choice.server,
    };

/// What the phone does when it has kept no choice: a build with a server
/// of its own goes on as before the choice existed (signed-in lifters stay
/// signed in), a build without one keeps everything on the phone.
DataHomeChoice initialChoice(
  DataHomeChoice? kept, {
  required bool buildHasServer,
}) =>
    kept ??
    (buildHasServer ? DataHomeChoice.defaultServer : DataHomeChoice.device);
