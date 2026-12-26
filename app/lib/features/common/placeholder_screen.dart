import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'glass/glass.dart';

/// Stands in for a screen that is not built yet.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({required this.title, this.icon, super.key});

  final String title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(title)),
      body: Center(
        child: Icon(icon ?? Icons.construction_rounded, size: 40, color: c.li),
      ),
    );
  }
}
