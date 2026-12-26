import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// The space a button keeps on each side of its label.
const _labelPadding = 24.0;
const _gap = 8.0;

/// Whether labels [widths] wide each fit on one line in half of [width]
/// (less the gap between the buttons and their own padding).
bool labelsFitSideBySide(double width, List<double> widths) {
  final half = (width - _gap) / 2 - 2 * _labelPadding;
  return widths.every((label) => label <= half);
}

/// Two buttons for one choice: the main one tinted, the other outlined.
/// Side by side when both labels fit on one line there, else one under
/// the other at full width, so a label is never cut or pushed off centre.
class ButtonPair extends StatelessWidget {
  const ButtonPair({
    required this.primaryLabel,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
    this.primaryKey,
    this.secondaryKey,
    super.key,
  });

  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String secondaryLabel;
  final VoidCallback? onSecondary;
  final Key? primaryKey;
  final Key? secondaryKey;

  double _labelWidth(BuildContext context, String label) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: AppText.button),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final primary = FilledButton.tonal(
      key: primaryKey,
      onPressed: onPrimary,
      child: Text(primaryLabel, textAlign: TextAlign.center),
    );
    final secondary = OutlinedButton(
      key: secondaryKey,
      onPressed: onSecondary,
      child: Text(secondaryLabel, textAlign: TextAlign.center),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final fits = labelsFitSideBySide(constraints.maxWidth, [
          _labelWidth(context, primaryLabel),
          _labelWidth(context, secondaryLabel),
        ]);
        if (fits) {
          return Row(
            children: [
              Expanded(child: primary),
              const SizedBox(width: _gap),
              Expanded(child: secondary),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            primary,
            const SizedBox(height: _gap),
            secondary,
          ],
        );
      },
    );
  }
}
