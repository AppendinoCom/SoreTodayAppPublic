import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../common/layout/window_shape.dart';
import '../run_widgets.dart';

/// A section of a library page: a title and, on the right, an optional
/// link to all of it ("See all 9"), then its content.
class LibrarySection extends StatelessWidget {
  const LibrarySection({
    required this.title,
    required this.child,
    this.action,
    this.onAction,
    this.actionKey,
    super.key,
  });

  final String title;
  final Widget child;

  /// The link's text; shown only with [onAction].
  final String? action;
  final VoidCallback? onAction;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final link = action;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(4, 24, 0, 8),
          // In line with the head of the section beside it, link or not.
          constraints: WindowShape.of(context) == WindowShape.tall
              ? const BoxConstraints(minHeight: 72)
              : null,
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.section.copyWith(color: c.tx, fontSize: 20),
                  ),
                ),
              ),
              if (link != null && onAction != null)
                TextButton(
                  key: actionKey,
                  onPressed: onAction,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(link),
                ),
            ],
          ),
        ),
        child,
      ],
    );
  }
}

/// Rows in one card, a hairline between them.
class LibraryList extends StatelessWidget {
  const LibraryList({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, row) in children.indexed) ...[
            if (index > 0) Divider(height: 1, indent: 68, color: c.divider),
            row,
          ],
        ],
      ),
    );
  }
}

/// A row of a [LibraryList]: an icon tile, a title, a line under it and a
/// chevron; a tap opens it.
class LibraryRow extends StatelessWidget {
  const LibraryRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.color,
    this.tint,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? color;
  final Color? tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final line = subtitle;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
        child: Row(
          children: [
            IconTile(icon, color: color ?? c.mu, tint: tint ?? c.seg),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.cardTitleSm.copyWith(color: c.tx),
                  ),
                  if (line != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      line,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: c.li),
          ],
        ),
      ),
    );
  }
}
