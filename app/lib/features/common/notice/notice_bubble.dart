import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'notice_logic.dart';

/// The bubble of one notice: a rounded piece of glass with the kind's icon,
/// one or two lines of text and at most one button. A notice that stays
/// until dismissed also shows a small close mark; the others go on their
/// own or with a swipe.
class NoticeBubble extends StatelessWidget {
  const NoticeBubble({
    required this.notice,
    required this.onAction,
    required this.onClose,
    super.key,
  });

  final Notice notice;
  final VoidCallback onAction;

  /// Shown as the close mark; `null` hides it.
  final VoidCallback? onClose;

  static const _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(18)),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = AppLocalizations.of(context);
    final action = notice.action;
    return GlassSurface(
      shape: _shape,
      child: Material(
        type: MaterialType.transparency,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              14,
              8,
              action == null && onClose == null ? 16 : 6,
              8,
            ),
            child: Row(
              children: [
                _KindIcon(notice.kind),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    notice.text,
                    key: const ValueKey('notice_text'),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodySm.copyWith(
                      color: c.tx,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (action != null)
                  TextButton(
                    key: const ValueKey('notice_action'),
                    onPressed: onAction,
                    style: TextButton.styleFrom(foregroundColor: c.acd),
                    child: Text(action.label ?? l10n.noticeUndo),
                  ),
                if (onClose != null)
                  IconButton(
                    key: const ValueKey('notice_close'),
                    onPressed: onClose,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: c.mu,
                      semanticLabel: l10n.noticeDismiss,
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

class _KindIcon extends StatelessWidget {
  const _KindIcon(this.kind);

  final NoticeKind kind;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final (icon, color, tint) = switch (kind) {
      NoticeKind.undo => (Icons.delete_outline_rounded, c.mu, c.seg),
      NoticeKind.success => (Icons.check_rounded, c.gr, c.grl),
      NoticeKind.info => (Icons.info_outline_rounded, c.bl, c.bll),
      NoticeKind.error => (Icons.error_outline_rounded, c.rd, c.rdl),
    };
    return ExcludeSemantics(
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}
