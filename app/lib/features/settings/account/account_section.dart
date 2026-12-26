import '../../../data/account/plan_manager_providers.dart';
import '../../coaching/coach_mode_tile.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';

import 'package:url_launcher/url_launcher.dart';

import '../../../data/account/server_connection.dart';
import '../../../data/account/auth_gateway.dart';
import '../../../domain/account/account_capabilities.dart';
import '../../../domain/account/data_home.dart';
import '../../../domain/sync/sync_status.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data_sheets.dart';
import '../settings_widgets.dart';
import 'account_controller.dart';
import 'account_sheets.dart';
import 'capabilities_provider.dart';
import 'health_sync.dart';
import 'server_choice.dart';
import 'web_tools_tile.dart';
import '../../common/notice/notice.dart';

/// Sign-in and sync: what this build can do, who is signed in, how the
/// last sync went.
class AccountSection extends ConsumerWidget {
  const AccountSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(accountControllerProvider);
    ref.listen(accountControllerProvider.select((s) => s.mustChoose), (
      _,
      mustChoose,
    ) {
      if (mustChoose) _chooseAccount(context, ref);
    });
    ref.listen(accountControllerProvider.select((s) => s.asksHealth), (
      _,
      asks,
    ) {
      // Under another page or sheet, the one that signed in asks.
      if (asks && (ModalRoute.isCurrentOf(context) ?? true)) {
        askHealthSync(context, ref);
      }
    });
    return SettingsGroup(
      label: l10n.settingsGroupAccount,
      children: [
        _dataHome(context, ref, l10n),
        ...switch (state) {
          AccountState(hasAccounts: false) => const <Widget>[],
          AccountState(:final user?) => _signedIn(
            context,
            ref,
            l10n,
            state,
            user,
          ),
          _ => _signedOut(context, ref, l10n),
        },
      ],
    );
  }

  /// Where the data lives, and the way to change it (ADR 0003).
  Widget _dataHome(BuildContext context, WidgetRef ref, AppLocalizations l10n) {
    final connection = ref.watch(serverConnectionProvider);
    final server = connection.server;
    final home = connection.choice.home;
    return SettingsTile(
      key: const ValueKey('account_data_home'),
      icon: home == DataHome.device
          ? Icons.phone_iphone_rounded
          : Icons.cloud_outlined,
      title: l10n.accountServerTitle,
      subtitle: switch (home) {
        DataHome.device => l10n.serverDeviceOnly,
        DataHome.defaultServer => l10n.serverDefault,
        DataHome.otherServer when server != null => l10n.serverOtherCurrent(
          server.name,
          server.host,
        ),
        DataHome.otherServer => l10n.serverOther,
      },
      onTap: () => context.push(serverRoute),
    );
  }

  List<Widget> _signedOut(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    final c = context.c;
    return [
      SettingsTile(
        icon: Icons.cloud_sync_outlined,
        color: c.ac,
        tint: c.acl,
        title: l10n.settingsAccountTitle,
        subtitle: l10n.settingsAccountBody,
      ),
      _whatSyncs(l10n, signedIn: false),
      ...signInOptions(context, ref),
    ];
  }

  /// What the server says this account may not use (ADR 0002), in plain
  /// words, with the server's own account page where it names one.
  List<Widget> _withheld(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    AccountCapabilities? capabilities,
  ) {
    if (capabilities == null || !capabilities.withholds(Capability.sync)) {
      return const [];
    }
    final server = ref.watch(serverConnectionProvider).server;
    final account = server?.accountUrl;
    return [
      SettingsTile(
        key: const ValueKey('account_sync_withheld'),
        icon: Icons.cloud_off_outlined,
        color: context.c.rd,
        title: l10n.accountSyncNotAllowed,
        subtitle: account == null || server == null
            ? null
            : l10n.accountNotAllowedOpen(server.name),
        onTap: account == null
            ? null
            : () => launchUrl(account, mode: LaunchMode.externalApplication),
      ),
    ];
  }

  List<Widget> _signedIn(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    AccountState state,
    AccountUser user,
  ) {
    final c = context.c;
    final controller = ref.read(accountControllerProvider.notifier);
    final sync = state.sync;
    final capabilities = ref.watch(accountCapabilitiesProvider).value;
    return [
      ..._withheld(context, ref, l10n, capabilities),
      if (state.mustChoose)
        SettingsTile(
          icon: Icons.warning_amber_rounded,
          color: c.rd,
          title: l10n.accountSwitchTitle,
          onTap: () => _chooseAccount(context, ref),
        ),
      SettingsTile(
        icon: Icons.account_circle_outlined,
        color: c.ac,
        tint: c.acl,
        title: user.email ?? l10n.accountSignedIn,
        subtitle: user.email == null ? null : l10n.accountSignedIn,
      ),
      _whatSyncs(l10n, signedIn: true),
      const HealthSyncTile(),
      if (ref.watch(planManagerProvider).value case final coach?)
        SettingsTile(
          key: const ValueKey('account_coach'),
          icon: Icons.supervisor_account_outlined,
          title: l10n.coachPageRow,
          subtitle: coach.name,
          onTap: () => context.push(coachRoute),
        ),
      const CoachModeTile(),
      const CoachClientsTile(),
      SettingsTile(
        key: const ValueKey('account_sync_now'),
        icon: sync.problem == null
            ? Icons.sync_rounded
            : Icons.sync_problem_rounded,
        color: sync.problem == null ? null : c.rd,
        title: l10n.accountSyncNow,
        subtitle: _syncLine(context, l10n, sync),
        trailing: sync.isSyncing
            ? SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: c.ac),
              )
            : null,
        onTap: sync.isSyncing ? null : () => controller.syncNow(asked: true),
      ),
      const WebToolsTile(),
      SettingsTile(
        icon: Icons.logout_rounded,
        title: l10n.accountSignOut,
        onTap: () async {
          if (await confirmSignOut(context)) await controller.signOut();
        },
      ),
      SettingsTile(
        icon: Icons.delete_outline_rounded,
        color: c.rd,
        title: l10n.accountDelete,
        titleColor: c.rd,
        onTap: () => _deleteAccount(context, ref),
      ),
    ];
  }

  /// What goes to the account, health data named (docs/WELLNESS.md 1.7):
  /// shown before signing in and while signed in, when the switch below it
  /// names the health data.
  Widget _whatSyncs(AppLocalizations l10n, {required bool signedIn}) =>
      SettingsTile(
        key: const ValueKey('account_what_syncs'),
        icon: Icons.health_and_safety_outlined,
        title: l10n.accountWhatSyncs,
        subtitle: [
          l10n.accountWhatSyncsBody,
          if (!signedIn)
            l10n.accountWhatSyncsHealth(l10n.accountHealthSyncCovers),
        ].join('\n'),
      );

  String _syncLine(
    BuildContext context,
    AppLocalizations l10n,
    SyncStatus sync,
  ) {
    if (sync.isSyncing) return l10n.accountSyncing;
    final problem = sync.problem;
    if (problem != null) {
      return switch (problem) {
        SyncProblem.offline => l10n.accountSyncOffline,
        SyncProblem.signedOut => l10n.accountSyncSignedOut,
        SyncProblem.server => l10n.accountSyncServer,
        SyncProblem.notAllowed => l10n.accountSyncNotAllowed,
      };
    }
    final at = sync.lastSyncedAt;
    if (at == null) return l10n.accountNeverSynced;
    return l10n.accountLastSynced(_moment(context, at.toLocal()));
  }

  String _moment(BuildContext context, DateTime at) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    final today =
        at.year == now.year && at.month == now.month && at.day == now.day;
    return today
        ? DateFormat.Hm(locale).format(at)
        : DateFormat.MMMd(locale).add_Hm().format(at);
  }

  Future<void> _chooseAccount(BuildContext context, WidgetRef ref) async {
    final replace = await showAccountSwitch(context);
    await ref.read(accountControllerProvider.notifier).choose(replace: replace);
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    final isOurs =
        ref.read(serverConnectionProvider).choice.home ==
        DataHome.defaultServer;
    final confirmed = await confirmDeletion(
      context,
      title: l10n.accountDeleteTitle,
      body: l10n.accountDeleteBody,
    );
    if (!confirmed) return;
    final deletion = await ref
        .read(accountControllerProvider.notifier)
        .deleteAccount();
    switch (deletion) {
      case AccountDeletion.done:
        notices.show(l10n.accountDeleteDone);
      case AccountDeletion.signInStays:
        if (context.mounted) await showSignInStays(context, isOurs: isOurs);
      case AccountDeletion.failed:
        notices.error(l10n.accountDeleteFailed);
    }
  }
}
