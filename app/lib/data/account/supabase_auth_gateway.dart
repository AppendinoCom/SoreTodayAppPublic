import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../sync/sync_api.dart';
import 'app_config.dart';
import 'auth_gateway.dart';

/// Whether [startSupabase] brought Supabase up.
bool get isSupabaseStarted => _started;
bool _started = false;

/// Brings Supabase up for the server at [url] with its public [key];
/// sessions are kept on the device (per server) and renewed on their own.
/// `false` when it failed: the app then runs without an account rather
/// than not at all.
Future<bool> startSupabase({required String url, required String key}) async {
  try {
    await Supabase.initialize(
      url: url,
      publishableKey: key,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
    _started = true;
  } on Object catch (error) {
    debugPrint('Accounts not started: ${error.runtimeType}');
  }
  return _started;
}

/// Takes Supabase down, so it can start again for another server (ADR
/// 0003: one server at a time). The session stays kept for its server.
Future<void> stopSupabase() async {
  if (!_started) return;
  _started = false;
  try {
    await Supabase.instance.dispose();
  } on Object catch (error) {
    debugPrint('Accounts not stopped cleanly: ${error.runtimeType}');
  }
}

/// [AuthGateway] over Supabase Auth: Apple (natively on iOS, in the
/// browser elsewhere), Google in the browser, e-mail by a one-time code or
/// the link in the same e-mail. The browser and the e-mail link come back
/// through [AppConfig.loginCallback].
class SupabaseAuthGateway implements AuthGateway, SessionTokens {
  SupabaseAuthGateway(this._auth);

  final GoTrueClient _auth;
  final _appleCodes = StreamController<String>.broadcast();

  @override
  AccountUser? get current => _userOf(_auth.currentUser);

  @override
  Stream<AccountUser?> get changes =>
      _auth.onAuthStateChange.map((state) => _userOf(state.session?.user));

  @override
  SessionTokens get tokens => this;

  @override
  Future<String?> accessToken() async => _auth.currentSession?.accessToken;

  @override
  Future<String?> refresh() async {
    try {
      return (await _auth.refreshSession()).session?.accessToken;
    } on AuthException {
      return null;
    }
  }

  @override
  Stream<String> get appleCodes => _appleCodes.stream;

  @override
  Future<void> signInWithApple() =>
      Platform.isIOS ? _nativeApple() : _browser(OAuthProvider.apple);

  @override
  Future<void> signInWithGoogle() => _browser(OAuthProvider.google);

  @override
  Future<void> sendEmailCode(String email) => _guard(
    () => _auth.signInWithOtp(
      email: email,
      emailRedirectTo: AppConfig.loginCallback,
    ),
  );

  @override
  Future<void> verifyEmailCode(String email, String code) => _guard(
    () => _auth.verifyOTP(email: email, token: code, type: OtpType.email),
    wrongCode: true,
  );

  @override
  Future<void> signOut() => _auth.signOut(scope: SignOutScope.local);

  Future<void> _browser(OAuthProvider provider) => _guard(
    () => _auth.signInWithOAuth(
      provider,
      redirectTo: AppConfig.loginCallback,
      authScreenLaunchMode: LaunchMode.externalApplication,
    ),
  );

  /// Sign in with Apple on the device; Supabase checks the token Apple
  /// gives against the nonce.
  Future<void> _nativeApple() => _guard<void>(() async {
    final rawNonce = _auth.generateRawNonce();
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [AppleIDAuthorizationScopes.email],
      nonce: sha256.convert(utf8.encode(rawNonce)).toString(),
    );
    final token = credential.identityToken;
    if (token == null) throw const SignInFailure(SignInProblem.failed);
    await _auth.signInWithIdToken(
      provider: OAuthProvider.apple,
      idToken: token,
      nonce: rawNonce,
    );
    _appleCodes.add(credential.authorizationCode);
  });

  Future<void> _guard<T>(
    Future<T> Function() work, {
    bool wrongCode = false,
  }) async {
    try {
      await work();
    } on SignInWithAppleAuthorizationException catch (error) {
      throw SignInFailure(
        error.code == AuthorizationErrorCode.canceled
            ? SignInProblem.cancelled
            : SignInProblem.failed,
        error,
      );
    } on AuthRetryableFetchException catch (error) {
      throw SignInFailure(SignInProblem.offline, error);
    } on AuthException catch (error) {
      throw SignInFailure(
        wrongCode ? SignInProblem.wrongCode : SignInProblem.failed,
        error,
      );
    } on SocketException catch (error) {
      throw SignInFailure(SignInProblem.offline, error);
    }
  }
}

AccountUser? _userOf(User? user) =>
    user == null ? null : AccountUser(id: user.id, email: user.email);
