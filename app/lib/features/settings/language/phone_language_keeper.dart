import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/language_providers.dart';

/// Keeps the app in the phone's language when the lifter changes it in
/// the system settings while the app is open.
class PhoneLanguageKeeper extends ConsumerStatefulWidget {
  const PhoneLanguageKeeper({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<PhoneLanguageKeeper> createState() => _State();
}

class _State extends ConsumerState<PhoneLanguageKeeper>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) =>
      ref.invalidate(phoneLanguagesProvider);

  @override
  Widget build(BuildContext context) => widget.child;
}
