import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../sentence_case.dart';

/// A card of choice rows (value rows, steppers, switches) parted by
/// hairlines, as the settings cards are.
class ChoiceGroup extends StatelessWidget {
  const ChoiceGroup({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final radius = BorderRadius.circular(AppRadii.card);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: radius,
        border: Border.all(color: c.bd),
        boxShadow: context.shadows.card,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, child) in children.indexed) ...[
              if (index > 0) Divider(height: 1, indent: 16, color: c.divider),
              child,
            ],
          ],
        ),
      ),
    );
  }
}

/// A quiet capitalised label over a choice (`SHOW`).
class ChoiceLabel extends StatelessWidget {
  const ChoiceLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
    child: Semantics(
      header: true,
      child: Text(
        text.upperIn(context),
        style: AppText.eyebrow.copyWith(color: context.c.mu),
      ),
    ),
  );
}

/// The title of a choice row with an optional line under it.
class ChoiceRowTitle extends StatelessWidget {
  const ChoiceRowTitle({required this.title, this.hint, super.key});

  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppText.bodyLg.copyWith(color: c.tx)),
        if (hint case final hint?) ...[
          const SizedBox(height: 2),
          Text(hint, style: AppText.secondary.copyWith(color: c.mu)),
        ],
      ],
    );
  }
}

/// A row that turns something on or off; the whole row is the switch.
class ChoiceSwitchRow extends StatelessWidget {
  const ChoiceSwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.hint,
    super.key,
  });

  final String title;
  final String? hint;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(!value);
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
            child: Row(
              children: [
                Expanded(
                  child: ChoiceRowTitle(title: title, hint: hint),
                ),
                const SizedBox(width: 12),
                ExcludeSemantics(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 50,
                    height: 30,
                    padding: const EdgeInsets.all(3),
                    alignment: value
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    decoration: BoxDecoration(
                      color: value ? c.ac : c.seg,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: value ? Colors.transparent : c.bds,
                      ),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.onScrim,
                        shape: BoxShape.circle,
                      ),
                      child: const SizedBox.square(dimension: 22),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
