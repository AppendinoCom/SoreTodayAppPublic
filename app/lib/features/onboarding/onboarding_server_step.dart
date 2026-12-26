import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/account/data_home.dart';
import '../../l10n/generated/app_localizations.dart';
import '../settings/account/server_choice.dart';
import 'onboarding_controller.dart';
import 'onboarding_widgets.dart';

/// "Where your data lives" (ADR 0003): this phone only, the Sore Today
/// server, or another server by its address. A server is signed in to
/// right here (or later, from Settings); the training made so far goes up
/// with the first sync.
class ServerStep extends ConsumerStatefulWidget {
  const ServerStep({super.key});

  @override
  ConsumerState<ServerStep> createState() => _ServerStepState();
}

class _ServerStepState extends ConsumerState<ServerStep> {
  bool _busy = false;

  Future<void> _pick(DataHome home) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final controller = ref.read(onboardingControllerProvider.notifier);
      if (!await chooseDataHome(context, ref, home) || !mounted) return;
      if (home != DataHome.device) await offerSignIn(context, ref);
      await controller.next();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AbsorbPointer(
      absorbing: _busy,
      child: ChoiceList(
        title: l10n.obServerTitle,
        hint: l10n.obServerHint,
        children: [DataHomeCards(onPick: _pick)],
      ),
    );
  }
}
