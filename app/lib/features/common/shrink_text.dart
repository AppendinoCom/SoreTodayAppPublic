import 'package:flutter/widgets.dart';

/// A label on one line that gets smaller in a tight place instead of
/// being cut: a word that is short in English is long in some languages.
class ShrinkText extends StatelessWidget {
  const ShrinkText(
    this.text, {
    this.style,
    this.alignment = AlignmentDirectional.centerStart,
    super.key,
  });

  final String text;
  final TextStyle? style;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: alignment,
    child: Text(text, maxLines: 1, softWrap: false, style: style),
  );
}
