import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/account/account_providers.dart';
import '../../../data/account/auth_gateway.dart';
import '../../../data/account/server_connection.dart';
import '../../../domain/account/data_home.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/notice/notice.dart';
import '../../onboarding/onboarding_widgets.dart' show ChoiceCard;
import '../settings_widgets.dart';
import 'account_controller.dart';
import 'account_sheets.dart';
import 'health_sync.dart';
import 'server_sheets.dart';
import 'server_switch.dart';
import 'sign_in_terms.dart';

/// The three places the lifter's data can live (ADR 0003), as cards: this
/// device, the server of this build (left out in a build without one) and
/// another server. [selected] marks the current one, none on a first start.
class DataHomeCards extends ConsumerWidget {
  const DataHomeCards({required this.onPick, this.selected, super.key});

  final ValueChanged<DataHome> onPick;
  final DataHome? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final buildServer = ref.watch(buildServerProvider);
    final connection = ref.watch(serverConnectionProvider);
    final other = connection.choice.home == DataHome.otherServer
        ? connection.server
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoiceCard(
          key: const ValueKey('data_home_device'),
          icon: Icons.phone_iphone_rounded,
          label: l10n.serverDeviceOnly,
          hint: l10n.serverDeviceOnlyHint,
          isSelected: selected == DataHome.device,
          onTap: () => onPick(DataHome.device),
        ),
        if (buildServer != null) ...[
          const SizedBox(height: 10),
          ChoiceCard(
            key: const ValueKey('data_home_default'),
            icon: Icons.cloud_outlined,
            label: l10n.serverDefault,
            hint: l10n.serverDefaultHint,
            isSelected: selected == DataHome.defaultServer,
            onTap: () => onPick(DataHome.defaultServer),
          ),
        ],
        const SizedBox(height: 10),
        ChoiceCard(
          key: const ValueKey('data_home_other'),
          icon: Icons.dns_outlined,
          label: l10n.serverOther,
          hint: other == null
              ? l10n.serverOtherHint
              : l10n.serverOtherCurrent(other.name, other.host),
          isSelected: selected == DataHome.otherServer,
          onTap: () => onPick(DataHome.otherServer),
        ),
      ],
    );
  }
}

/// The name the lifter knows the current server by.
String serverName(AppLocalizations l10n, WidgetRef ref) {
  final connection = ref.read(serverConnectionProvider);
  return switch (connection.choice.home) {
    DataHome.device => l10n.serverDeviceOnly,
    DataHome.defaultServer => l10n.serverDefault,
    DataHome.otherServer => connection.server?.name ?? l10n.serverOther,
  };
}

/// Moves the data home to [home] after what it needs: the address of
/// another server, and a yes before leaving a server signed in to. `true`
/// when the data home changed (or was already there).
Future<bool> chooseDataHome(
  BuildContext context,
  WidgetRef ref,
  DataHome home,
) async {
  final current = ref.read(serverConnectionProvider).choice;
  var choice = DataHomeChoice(home);
  if (home == DataHome.otherServer) {
    final server = await askOtherServer(context);
    if (server == null || !context.mounted) return false;
    choice = DataHomeChoice(home, server: server, checkedAt: DateTime.now());
  }
  final signedIn = ref.read(accountControllerProvider).user != null;
  if (signedIn && !current.sameAs(choice)) {
    final l10n = AppLocalizations.of(context);
    final leave = await confirmServerSwitch(
      context,
      serverName(l10n, ref),
      toDevice: home == DataHome.device,
    );
    if (!leave) {
      return false;
    }
  }
  await switchDataHome(ref, choice);
  return true;
}

/// What signing in means, then the ways in the current server offers: Apple
/// where this phone signs in with it natively, Google, and the e-mail code.
List<Widget> signInOptions(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context);
  final methods =
      ref.watch(serverConnectionProvider).server?.signInMethods ??
      const {'email', 'apple', 'google'};
  Future<void> signIn(Future<void> Function(AuthGateway) how) async {
    final gateway = ref.read(authGatewayProvider);
    if (gateway == null) return;
    final problem = await signInProblemOf(() => how(gateway));
    if (problem != null && context.mounted) {
      Notices.of(context).error(signInMessage(l10n, problem));
    }
  }

  return [
    const SignInTerms(),
    if (ref.watch(appleSignInProvider) && methods.contains('apple'))
      SettingsTile(
        icon: Icons.apple_rounded,
        title: l10n.settingsAccountApple,
        onTap: () => signIn((gateway) => gateway.signInWithApple()),
      ),
    if (methods.contains('google'))
      SettingsTile(
        icon: Icons.g_mobiledata_rounded,
        title: l10n.settingsAccountGoogle,
        onTap: () => signIn((gateway) => gateway.signInWithGoogle()),
      ),
    if (methods.contains('email'))
      SettingsTile(
        key: const ValueKey('sign_in_email'),
        icon: Icons.mail_outline_rounded,
        title: l10n.settingsAccountEmail,
        onTap: () async {
          final signIn = ref.read(emailSignInProvider);
          if (signIn == null) return;
          await showEmailSignIn(context, signIn);
          if (context.mounted) await askHealthSync(context, ref);
        },
      ),
  ];
}

/// Offers signing in to the server just chosen; closes on its own once
/// the lifter is in, and then asks about health data.
Future<void> offerSignIn(BuildContext context, WidgetRef ref) async {
  if (ref.read(authGatewayProvider) == null) return;
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _SignInSheet(),
  );
  if (context.mounted) await askHealthSync(context, ref);
}

class _SignInSheet extends ConsumerWidget {
  const _SignInSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    ref.listen(accountControllerProvider.select((s) => s.user), (_, user) {
      if (user != null) closeOwnSheet(context);
    });
    return AccountSheet(
      title: l10n.serverSignInTitle(serverName(l10n, ref)),
      body: l10n.serverSignInBody,
      children: [
        SettingsCard(children: signInOptions(context, ref)),
        const SizedBox(height: 4),
        TextButton(
          key: const ValueKey('sign_in_later'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.serverSignInLater),
        ),
      ],
    );
  }
}
