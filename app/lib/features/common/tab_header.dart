import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// The header of every tab: a large title, an optional line above it (the
/// date on Today) and actions on the right. The same height whatever the
/// actions, so titles line up from tab to tab.
class TabHeader extends StatelessWidget {
  const TabHeader({
    required this.title,
    this.overline,
    this.actions = const [],
    super.key,
  });

  final String title;

  /// A short line above the title.
  final String? overline;
  final List<Widget> actions;

  /// The padding of a tab's content beside the header, so both line up.
  static const sidePadding = 16.0;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final line = overline;
    return Padding(
      padding: const EdgeInsets.fromLTRB(sidePadding + 4, 8, 8, 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (line != null)
                    Text(
                      line,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.secondary.copyWith(color: c.mu),
                    ),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.screenTitle.copyWith(color: c.tx),
                    ),
                  ),
                ],
              ),
            ),
            IconTheme(
              data: IconThemeData(color: c.mu),
              child: Row(mainAxisSize: MainAxisSize.min, children: actions),
            ),
          ],
        ),
      ),
    );
  }
}
