import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/notification_permission.dart';
import '../../l10n/generated/app_localizations.dart';
import 'settings_widgets.dart';

/// Shown under the timer sound while the system does not let the app
/// notify: the end of a rest is then silent with the phone locked or the
/// app in the background. A tap asks the system again. Checked once more
/// whenever the app comes back (the lifter may have changed it in the
/// system settings meanwhile).
class RestSoundNotice extends ConsumerStatefulWidget {
  const RestSoundNotice({super.key});

  @override
  ConsumerState<RestSoundNotice> createState() => _RestSoundNoticeState();
}

class _RestSoundNoticeState extends ConsumerState<RestSoundNotice>
    with WidgetsBindingObserver {
  bool _granted = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final granted = await ref.read(notificationPermissionProvider).isGranted();
    if (mounted && granted != _granted) setState(() => _granted = granted);
  }

  Future<void> _ask() async {
    final granted = await ref.read(notificationPermissionProvider).request();
    if (mounted) setState(() => _granted = granted);
  }

  @override
  Widget build(BuildContext context) {
    if (_granted) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SettingsTile(
      icon: Icons.notifications_off_rounded,
      color: c.ac,
      tint: c.acl,
      title: l10n.settingsTimerLockedSilent,
      subtitle: l10n.settingsTimerLockedSilentHint,
      onTap: _ask,
    );
  }
}
