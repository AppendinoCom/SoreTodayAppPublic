import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../settings_widgets.dart';

/// Languages to pick one of, a row each, the picked one ticked.
class LanguageList<T> extends StatelessWidget {
  const LanguageList({
    required this.options,
    required this.selected,
    required this.onPicked,
    super.key,
  });

  /// Each value with the name it goes by.
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onPicked;

  @override
  Widget build(BuildContext context) => SettingsCard(
    children: [for (final (value, name) in options) _row(context, value, name)],
  );

  Widget _row(BuildContext context, T value, String name) {
    final c = context.c;
    final isPicked = value == selected;
    return Semantics(
      button: true,
      selected: isPicked,
      child: InkWell(
        key: ValueKey('language_$name'),
        onTap: () {
          if (isPicked) return;
          HapticFeedback.selectionClick();
          onPicked(value);
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: AppText.cardTitleSm.copyWith(color: c.tx),
                  ),
                ),
                if (isPicked) Icon(Icons.check_rounded, color: c.ac),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
