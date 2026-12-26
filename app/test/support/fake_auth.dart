import 'dart:async';

import 'package:soretoday/data/account/auth_gateway.dart';

import 'sync_devices.dart';

/// Signing in without Supabase: every way in signs in as [nextUser], and
/// the e-mail code [code] is the only one that works.
class FakeAuthGateway implements AuthGateway {
  FakeAuthGateway({AccountUser? signedIn}) : _current = signedIn;

  final _changes = StreamController<AccountUser?>.broadcast();
  AccountUser? _current;
  AccountUser nextUser = const AccountUser(
    id: 'lifter',
    email: 'lifter@example.com',
  );
  String code = '123456';
  final sentCodes = <String>[];

  @override
  final FakeTokens tokens = FakeTokens();

  @override
  AccountUser? get current => _current;

  @override
  Stream<AccountUser?> get changes => _changes.stream;

  void _become(AccountUser? user) {
    _current = user;
    _changes.add(user);
  }

  @override
  Future<void> signInWithApple() async {
    _become(nextUser);
    if (appleCode case final code?) _appleCodes.add(code);
  }

  /// The code Apple gives with a sign-in; none by default.
  String? appleCode;
  final _appleCodes = StreamController<String>.broadcast();

  @override
  Stream<String> get appleCodes => _appleCodes.stream;

  @override
  Future<void> signInWithGoogle() async => _become(nextUser);

  @override
  Future<void> sendEmailCode(String email) async => sentCodes.add(email);

  @override
  Future<void> verifyEmailCode(String email, String code) async {
    if (code != this.code) {
      throw const SignInFailure(SignInProblem.wrongCode);
    }
    _become(AccountUser(id: nextUser.id, email: email));
  }

  @override
  Future<void> signOut() async => _become(null);
}
