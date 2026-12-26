import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/account/server_connection.dart';
import '../../../domain/account/data_home.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/glass/glass.dart';
import 'account_controller.dart';
import 'server_choice.dart';

/// Settings, Account, *Where your data lives*: the same choice as the last
/// step of the first start. A new server signs the lifter out of the old
/// one; the account section then offers to sign in to the new one.
class ServerPage extends ConsumerStatefulWidget {
  const ServerPage({super.key});

  @override
  ConsumerState<ServerPage> createState() => _ServerPageState();
}

class _ServerPageState extends ConsumerState<ServerPage> {
  bool _busy = false;

  Future<void> _pick(DataHome home) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final navigator = Navigator.of(context);
      final changed = await chooseDataHome(context, ref, home);
      if (!changed || !mounted) return;
      // A server just chosen asks to sign in right away, as onboarding does.
      final signedIn = ref.read(accountControllerProvider).user != null;
      if (home != DataHome.device && !signedIn) await offerSignIn(context, ref);
      if (mounted) navigator.pop();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final current = ref.watch(serverConnectionProvider).choice.home;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.accountServerTitle)),
      body: Builder(
        builder: (context) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32).underBars(context),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 20),
              child: Text(
                l10n.serverPageIntro,
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            ),
            AbsorbPointer(
              absorbing: _busy,
              child: DataHomeCards(selected: current, onPick: _pick),
            ),
          ],
        ),
      ),
    );
  }
}
