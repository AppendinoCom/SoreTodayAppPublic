import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/model/choice_scale.dart';

/// The colours a value of a list can be shown in, as stored (`#RRGGBB`).
const choiceSwatches = [
  '#F9D648',
  '#F08A2C',
  '#D94141',
  '#E06AA6',
  '#7B4FC4',
  '#3C6FD1',
  '#3E9B4F',
  '#8B5A2B',
  '#2B2B2B',
  '#9E9E9E',
];

/// The colour [hex] (`#RRGGBB`) stands for; `null` for none or a malformed
/// one.
Color? colorOfHex(String? hex) {
  if (hex == null || !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(hex)) return null;
  return Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
}

/// A round swatch of a value's colour; a value without one shows a ring.
class ChoiceSwatch extends StatelessWidget {
  const ChoiceSwatch({required this.color, this.size = 14, super.key});

  final String? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fill = colorOfHex(color);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(
          color: fill == null ? context.c.li : context.c.bd,
          width: fill == null ? 1.5 : 1,
        ),
      ),
    );
  }
}

/// A value as a chip: its swatch and its label.
class ChoiceChipLabel extends StatelessWidget {
  const ChoiceChipLabel({
    required this.label,
    this.value,
    this.style,
    super.key,
  });

  final String label;

  /// The value of the list [label] names, for its colour.
  final ChoiceValue? value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (value != null) ...[
        ChoiceSwatch(color: value!.color, size: 12),
        const SizedBox(width: 5),
      ],
      Flexible(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
      ),
    ],
  );
}
