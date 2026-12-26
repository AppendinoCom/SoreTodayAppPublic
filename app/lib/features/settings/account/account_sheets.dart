import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/account/auth_gateway.dart';
import '../../../data/account/email_sign_in.dart';
import '../../../domain/site_links.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data_controller.dart';

/// Runs a sign-in; the problem when it did not work, `null` when it did or
/// the lifter called it off.
Future<SignInProblem?> signInProblemOf(Future<void> Function() signIn) async {
  try {
    await signIn();
    return null;
  } on SignInFailure catch (failure) {
    return failure.problem == SignInProblem.cancelled ? null : failure.problem;
  }
}

String signInMessage(AppLocalizations l10n, SignInProblem problem) =>
    switch (problem) {
      SignInProblem.wrongCode => l10n.accountSignInWrongCode,
      SignInProblem.offline => l10n.accountSignInOffline,
      SignInProblem.cancelled ||
      SignInProblem.failed => l10n.accountSignInFailed,
    };

/// The frame of the account sheets: a title, a line under it and what
/// follows, above the keyboard.
class AccountSheet extends StatelessWidget {
  const AccountSheet({
    required this.title,
    required this.body,
    required this.children,
    super.key,
  });

  final String title;
  final String body;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: AppText.section.copyWith(color: c.tx)),
            const SizedBox(height: 8),
            Text(body, style: AppText.bodySm.copyWith(color: c.mu)),
            const SizedBox(height: 18),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Closes the sheet [context] is in, and only that one: another may have
/// opened over it since.
void closeOwnSheet(BuildContext context) {
  final route = ModalRoute.of(context);
  if (route == null || !route.isActive) return;
  final navigator = Navigator.of(context);
  route.isCurrent ? navigator.pop() : navigator.removeRoute(route);
}

/// Asks before signing out; `true` to sign out.
Future<bool> confirmSignOut(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (context) => AccountSheet(
      title: l10n.accountSignOutTitle,
      body: l10n.accountSignOutBody,
      children: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.accountSignOut),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.settingsDataConfirmCancel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Says after deleting the account that its sign-in is still there, and who
/// removes it: us, or whoever runs the server.
Future<void> showSignInStays(BuildContext context, {required bool isOurs}) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (context) => AccountSheet(
      title: l10n.accountSignInStaysTitle,
      body: isOurs
          ? l10n.accountSignInStaysOurs(SiteLinks.contactEmail)
          : l10n.accountSignInStaysOther,
      children: [
        FilledButton(
          key: const ValueKey('sign_in_stays_done'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.settingsDataDone),
        ),
      ],
    ),
  );
}

/// Another account signed in on a device with data: back it up, replace
/// it, or sign out again. `true` to replace.
Future<bool> showAccountSwitch(BuildContext context) async {
  final replace = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isDismissible: false,
    enableDrag: false,
    useSafeArea: true,
    builder: (context) => const _AccountSwitchSheet(),
  );
  return replace ?? false;
}

class _AccountSwitchSheet extends ConsumerWidget {
  const _AccountSwitchSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final exporting = ref.watch(dataControllerProvider) == DataTask.exporting;
    return AccountSheet(
      title: l10n.accountSwitchTitle,
      body: l10n.accountSwitchBody,
      children: [
        OutlinedButton(
          onPressed: exporting
              ? null
              : () => ref.read(dataControllerProvider.notifier).exportBackup(),
          child: Text(l10n.accountSwitchBackup),
        ),
        const SizedBox(height: 8),
        FilledButton(
          key: const ValueKey('account_switch_replace'),
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: c.rd,
            foregroundColor: c.onAccent,
          ),
          child: Text(l10n.accountSwitchReplace),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.accountSwitchCancel),
        ),
      ],
    );
  }
}

/// Signs in by a code sent to an e-mail address.
Future<void> showEmailSignIn(BuildContext context, EmailSignIn signIn) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _EmailSignInSheet(signIn: signIn),
    );

class _EmailSignInSheet extends StatefulWidget {
  const _EmailSignInSheet({required this.signIn});

  final EmailSignIn signIn;

  @override
  State<_EmailSignInSheet> createState() => _EmailSignInSheetState();
}

class _EmailSignInSheetState extends State<_EmailSignInSheet> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  String? _sentTo;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() step, {VoidCallback? then}) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final problem = await signInProblemOf(step);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = problem == null ? null : signInMessage(l10n, problem);
    });
    if (problem == null) then?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sentTo = _sentTo;
    final email = _email.text.trim();
    return AccountSheet(
      title: l10n.settingsAccountEmail,
      body: sentTo == null
          ? l10n.settingsAccountBody
          : l10n.accountEmailSent(sentTo),
      children: [
        if (sentTo == null)
          TextField(
            key: const ValueKey('account_email'),
            controller: _email,
            autofocus: true,
            autocorrect: false,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(hintText: l10n.accountEmailHint),
            onChanged: (_) => setState(() {}),
          )
        else
          TextField(
            key: const ValueKey('account_code'),
            controller: _code,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(hintText: l10n.accountCodeHint),
            onChanged: (_) => setState(() {}),
          ),
        if (_error case final error?) ...[
          const SizedBox(height: 10),
          Text(error, style: AppText.caption.copyWith(color: context.c.rd)),
        ],
        const SizedBox(height: 14),
        if (sentTo == null)
          FilledButton(
            onPressed: _busy || !email.contains('@')
                ? null
                : () => _run(
                    () => widget.signIn.sendCode(email),
                    then: () => setState(() => _sentTo = email),
                  ),
            child: Text(l10n.accountEmailSend),
          )
        else
          FilledButton(
            onPressed: _busy || _code.text.trim().isEmpty
                ? null
                : () => _run(
                    () => widget.signIn.verify(sentTo, _code.text.trim()),
                    then: () => closeOwnSheet(context),
                  ),
            child: Text(l10n.accountCodeVerify),
          ),
      ],
    );
  }
}
