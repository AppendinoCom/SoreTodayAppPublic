/// Why the last sync did not get through.
enum SyncProblem {
  /// No connection, or the server did not answer.
  offline,

  /// The session ran out and could not be renewed: sign in again.
  signedOut,

  /// The server answered with an error.
  server,

  /// The server does not let this account sync (ADR 0002,
  /// `capability_required`): syncing pauses, the data stays here.
  notAllowed,
}

/// Where syncing stands, for the account screen.
class SyncStatus {
  const SyncStatus({this.isSyncing = false, this.lastSyncedAt, this.problem});

  static const idle = SyncStatus();

  final bool isSyncing;

  /// When a sync last went all the way through.
  final DateTime? lastSyncedAt;

  /// Why the last attempt failed; `null` when it went through.
  final SyncProblem? problem;

  SyncStatus started() =>
      SyncStatus(isSyncing: true, lastSyncedAt: lastSyncedAt, problem: problem);

  SyncStatus succeeded(DateTime at) => SyncStatus(lastSyncedAt: at);

  SyncStatus failed(SyncProblem why) =>
      SyncStatus(lastSyncedAt: lastSyncedAt, problem: why);
}
