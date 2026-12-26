import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/account/instance_reader.dart';
import '../../../domain/account/server_instance.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'account_sheets.dart';

String instanceMessage(AppLocalizations l10n, InstanceProblem problem) =>
    switch (problem) {
      InstanceProblem.empty => l10n.serverProblemEmpty,
      InstanceProblem.invalid => l10n.serverProblemInvalid,
      InstanceProblem.insecure => l10n.serverProblemInsecure,
      InstanceProblem.unreachable => l10n.serverProblemUnreachable,
      InstanceProblem.tooNew => l10n.serverProblemTooNew,
      InstanceProblem.tooOld => l10n.serverProblemTooOld,
      InstanceProblem.noSignIn => l10n.serverProblemNoSignIn,
    };

/// Reads a server's description; tests swap in their own servers.
typedef InstanceLookup = Future<ServerInstance> Function(Uri api);

final instanceLookupProvider = Provider<InstanceLookup>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return (api) => readServerInstance(api, client);
});

/// The lifter types a server's address; the app reads who answers there,
/// shows its name and address and connects only after *Connect* (ADR
/// 0003). `null` when they backed out.
Future<ServerInstance?> askOtherServer(BuildContext context) =>
    showModalBottomSheet<ServerInstance>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const _OtherServerSheet(),
    );

class _OtherServerSheet extends ConsumerStatefulWidget {
  const _OtherServerSheet();

  @override
  ConsumerState<_OtherServerSheet> createState() => _OtherServerSheetState();
}

class _OtherServerSheetState extends ConsumerState<_OtherServerSheet> {
  final _address = TextEditingController();
  ServerInstance? _found;
  InstanceProblem? _problem;
  bool _busy = false;

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      final api = parseServerAddress(_address.text);
      final found = await ref.read(instanceLookupProvider)(api);
      if (mounted) setState(() => _found = found);
    } on InstanceFailure catch (failure) {
      if (mounted) setState(() => _problem = failure.problem);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final found = _found;
    return found == null ? _entry(context) : _confirm(context, found);
  }

  Widget _entry(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final problem = _problem;
    return AccountSheet(
      title: l10n.serverAddressTitle,
      body: l10n.serverAddressBody,
      children: [
        TextField(
          key: const ValueKey('server_address'),
          controller: _address,
          autofocus: true,
          autocorrect: false,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.go,
          decoration: InputDecoration(hintText: l10n.serverAddressHint),
          onChanged: (_) => setState(() => _problem = null),
          onSubmitted: (_) => _busy ? null : _check(),
        ),
        if (problem != null) ...[
          const SizedBox(height: 10),
          Text(
            instanceMessage(l10n, problem),
            key: const ValueKey('server_problem'),
            style: AppText.caption.copyWith(color: context.c.rd),
          ),
        ],
        const SizedBox(height: 14),
        FilledButton(
          key: const ValueKey('server_check'),
          onPressed: _busy || _address.text.trim().isEmpty ? null : _check,
          child: Text(l10n.serverAddressCheck),
        ),
      ],
    );
  }

  Widget _confirm(BuildContext context, ServerInstance found) {
    final l10n = AppLocalizations.of(context);
    return AccountSheet(
      title: l10n.serverConfirmTitle(found.name),
      body: l10n.serverConfirmBody(found.host),
      children: [
        FilledButton(
          key: const ValueKey('server_connect'),
          onPressed: () => Navigator.of(context).pop(found),
          child: Text(l10n.serverConfirm),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => setState(() => _found = null),
          child: Text(l10n.serverBack),
        ),
      ],
    );
  }
}

/// Asks before leaving the server [name] the lifter is signed in to, for
/// another server or, with [toDevice], for this phone alone; `true` to
/// switch.
Future<bool> confirmServerSwitch(
  BuildContext context,
  String name, {
  bool toDevice = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (context) => AccountSheet(
      title: l10n.serverSwitchTitle(name),
      body: toDevice
          ? l10n.serverSwitchToDeviceBody(name)
          : l10n.serverSwitchBody(name),
      children: [
        FilledButton(
          key: const ValueKey('server_switch_confirm'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.serverSwitch),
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
