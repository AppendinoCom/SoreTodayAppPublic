import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../data/prefs_provider.dart';

/// Turns the device's screen lock off and on again; a test puts its own
/// here.
final screenWakeProvider = Provider<Future<void> Function(bool on)>(
  (ref) =>
      (on) => WakelockPlus.toggle(enable: on),
);

/// Keeps the screen on for as long as [child] is shown and the lifter has
/// `keepScreenAwake` on; lets it sleep again when it goes.
class KeepScreenAwake extends ConsumerStatefulWidget {
  const KeepScreenAwake({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<KeepScreenAwake> createState() => _KeepScreenAwakeState();
}

class _KeepScreenAwakeState extends ConsumerState<KeepScreenAwake> {
  late final Future<void> Function(bool on) _wake = ref.read(
    screenWakeProvider,
  );
  var _isOn = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      prefsProvider.select((prefs) => prefs.value?.keepScreenAwake ?? true),
      (_, wanted) => _set(wanted),
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _set(false);
    super.dispose();
  }

  void _set(bool on) {
    if (on == _isOn) return;
    _isOn = on;
    _wake(on).catchError((Object _) {
      // Some devices refuse, for example in low power mode; nothing the
      // lifter could do about it.
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
