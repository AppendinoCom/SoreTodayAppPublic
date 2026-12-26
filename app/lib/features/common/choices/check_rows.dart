import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import 'choice_group.dart';

/// Values to tick one by one, as a card of rows with a tick on each that
/// is on (`Pick each`). Each row's key is `<keyPrefix>_<value>`.
class CheckRows<T> extends StatelessWidget {
  const CheckRows({
    required this.values,
    required this.isOn,
    required this.labelOf,
    required this.onTap,
    required this.keyPrefix,
    this.detailOf,
    this.trailingOf,
    super.key,
  });

  final List<T> values;
  final bool Function(T value) isOn;
  final String Function(T value) labelOf;
  final ValueChanged<T> onTap;
  final String keyPrefix;

  /// A line under a row's label; `null` for none.
  final String? Function(T value)? detailOf;

  /// Something more for a row before its tick, such as how many there
  /// are of it; `null` for none.
  final Widget? Function(T value)? trailingOf;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ChoiceGroup(
      children: [
        for (final value in values)
          Semantics(
            button: true,
            selected: isOn(value),
            child: InkWell(
              key: Key('${keyPrefix}_$value'),
              onTap: () {
                HapticFeedback.selectionClick();
                onTap(value);
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            labelOf(value),
                            style: AppText.bodyLg.copyWith(color: c.tx),
                          ),
                          if (detailOf?.call(value) case final detail?)
                            Text(
                              detail,
                              style: AppText.caption.copyWith(color: c.mu),
                            ),
                        ],
                      ),
                    ),
                    ?trailingOf?.call(value),
                    SizedBox(
                      width: 22,
                      child: isOn(value)
                          ? Icon(Icons.check_rounded, size: 22, color: c.ac)
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
