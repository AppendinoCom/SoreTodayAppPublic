import '../sync/sync_api.dart';

/// The signed-in account, as far as the app needs to know it.
class AccountUser {
  const AccountUser({required this.id, this.email});

  /// The account's id on the server (`sub` of its token).
  final String id;
  final String? email;

  @override
  bool operator ==(Object other) =>
      other is AccountUser && other.id == id && other.email == email;

  @override
  int get hashCode => Object.hash(id, email);
}

/// Signing in and out, whatever does it (Supabase Auth in the app, a fake
/// in tests).
abstract interface class AuthGateway {
  /// The account signed in now, `null` when none.
  AccountUser? get current;

  /// Each change of [current].
  Stream<AccountUser?> get changes;

  /// The session's tokens for calls to the server.
  SessionTokens get tokens;

  Future<void> signInWithApple();

  /// Apple's one-time code of each native Sign in with Apple, once the
  /// lifter is signed in: the server needs it to end the sign-in at Apple
  /// when the account is deleted.
  Stream<String> get appleCodes;

  Future<void> signInWithGoogle();

  /// Sends a one-time code (and a sign-in link) to [email].
  Future<void> sendEmailCode(String email);

  /// Signs in with the code sent to [email].
  Future<void> verifyEmailCode(String email, String code);

  Future<void> signOut();
}

/// Why signing in did not work.
enum SignInProblem { cancelled, wrongCode, offline, failed }

class SignInFailure implements Exception {
  const SignInFailure(this.problem, [this.detail]);

  final SignInProblem problem;
  final Object? detail;

  @override
  String toString() => 'SignInFailure($problem, $detail)';
}
