/// What signing in does to the data on this device.
enum SignInStep {
  /// The account that owns the data signed in again: carry on where the
  /// last sync stopped, changes made while signed out included.
  resume,

  /// Nobody owned the data yet: it becomes the account's and all of it
  /// goes up, as a backup would.
  adopt,

  /// Another account owns the data and there is none worth keeping: start
  /// over as a new device of the new account.
  replaceEmpty,

  /// Another account owns data on this device. Never merged silently: the
  /// lifter decides, with the offer of a backup first.
  ask,
}

/// Decides [SignInStep] for [account] signing in on a device whose data
/// belongs to [owner] (`null`: to nobody yet).
SignInStep signInStep({
  required String? owner,
  required String account,
  required bool hasData,
}) {
  if (owner == account) return SignInStep.resume;
  if (owner == null) return SignInStep.adopt;
  return hasData ? SignInStep.ask : SignInStep.replaceEmpty;
}
