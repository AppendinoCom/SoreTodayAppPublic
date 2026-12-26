import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../common/reorder_parts.dart';

/// The least height of a row of the editor.
const double _rowHeight = 64;

/// A row with a handle to drag it by, a title, a line below it and
/// whatever follows; the building block of the editor's lists. The handle
/// drags at once, a long press on the rest of the row drags too.
class EditorTile extends StatelessWidget {
  const EditorTile({
    required this.index,
    required this.title,
    required this.onTap,
    this.detail,
    this.tags = const [],
    this.trailing,
    this.leading,
    this.isMuted = false,
    super.key,
  });

  /// Where the row stands in its reorderable list.
  final int index;
  final String title;
  final String? detail;
  final List<Widget> tags;
  final Widget? trailing;

  /// What stands between the handle and the title, such as a picture.
  final Widget? leading;
  final VoidCallback onTap;
  final bool isMuted;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final radius = BorderRadius.circular(AppRadii.cardSm);
    return Material(
      color: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: c.bd),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            ReorderHandle(index: index, height: _rowHeight),
            if (leading case final leading?) ...[
              leading,
              const SizedBox(width: 12),
            ],
            Expanded(
              child: LongPressToReorder(
                index: index,
                child: ConstrainedBox(
                  // As tall as the handle, so the row is held anywhere.
                  constraints: const BoxConstraints(minHeight: _rowHeight),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _TileText(
                      title: title,
                      detail: detail,
                      tags: tags,
                      isMuted: isMuted,
                    ),
                  ),
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// The title of a row, the line below it and its tags.
class _TileText extends StatelessWidget {
  const _TileText({
    required this.title,
    required this.detail,
    required this.tags,
    required this.isMuted,
  });

  final String title;
  final String? detail;
  final List<Widget> tags;
  final bool isMuted;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.cardTitleSm.copyWith(
              color: isMuted ? c.mu : c.tx,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (detail case final detail?)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                detail,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption.copyWith(color: c.mu),
              ),
            ),
          if (tags.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Wrap(spacing: 6, runSpacing: 6, children: tags),
            ),
        ],
      ),
    );
  }
}

/// What a row swiped away leaves behind while it goes.
class SwipeAwayBackground extends StatelessWidget {
  const SwipeAwayBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      alignment: AlignmentDirectional.centerEnd,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: c.rd.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadii.cardSm),
      ),
      child: Icon(Icons.delete_outline_rounded, color: c.rd),
    );
  }
}
