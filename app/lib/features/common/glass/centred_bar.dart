import 'package:flutter/widgets.dart';

/// A bar along the bottom of the window (the tabs, the workout in
/// progress, the running rest): as wide as on a phone at most, and in the
/// middle of a wider window.
class CentredBar extends StatelessWidget {
  const CentredBar({required this.child, super.key});

  final Widget child;

  static const double maxWidth = 440;

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}
