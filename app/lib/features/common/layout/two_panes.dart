import 'package:flutter/widgets.dart';

import '../glass/side_rail.dart';

/// Two panes that scroll on their own, meeting in the middle of the window:
/// there iPhone Duo folds, so nothing lies across the fold.
class TwoPanes extends StatelessWidget {
  const TwoPanes({required this.left, required this.right, super.key});

  final Widget left;
  final Widget right;

  /// Room between a pane's content and the middle.
  static const inner = 12.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final area = PageArea.maybeOf(context);
      final before = area?.left ?? 0, after = area?.right ?? 0;
      final middle = (before + box.maxWidth + after) / 2 - before;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: middle, child: left),
          Expanded(child: right),
        ],
      );
    },
  );
}

/// Two cards beside each other, their tops in line.
class SideBySide extends StatelessWidget {
  const SideBySide({
    required this.start,
    required this.end,
    this.gap = 16,
    super.key,
  });

  final Widget start;
  final Widget end;
  final double gap;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: start),
      SizedBox(width: gap),
      Expanded(child: end),
    ],
  );
}
