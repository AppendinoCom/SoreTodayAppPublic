import 'auth_gateway.dart';
import 'review_sign_in.dart';

/// Signing in by a code sent to an e-mail address. The stores' reviewers
/// cannot read the mail of their demo account: for its address alone no
/// mail is asked for, and the code they type is swapped for a real one.
class EmailSignIn {
  const EmailSignIn(this._gateway, this._review);

  final AuthGateway _gateway;

  /// `null` without a server to ask.
  final ReviewSignIn? _review;

  Future<void> sendCode(String email) async {
    if (isReviewEmail(email)) return;
    await _gateway.sendEmailCode(email);
  }

  /// Signs in with the [typed] code.
  Future<void> verify(String email, String typed) async {
    if (!isReviewEmail(email)) return _gateway.verifyEmailCode(email, typed);
    final code = await _review?.codeFor(email, typed);
    if (code == null) throw const SignInFailure(SignInProblem.wrongCode);
    await _gateway.verifyEmailCode(email, code);
  }
}
