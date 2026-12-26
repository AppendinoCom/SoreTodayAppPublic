/// What a notice is and how long it stays, without any widget.
library;

/// What a notice says about what just happened; it picks the icon, the
/// haptic and how long the notice stays.
enum NoticeKind {
  /// Something was removed and can be brought back: carries Undo.
  undo,

  /// Something the lifter asked for went through.
  success,

  /// A hint or a fact to know now.
  info,

  /// Something did not go through. Stays until dismissed.
  error,
}

/// The one button a notice may carry.
class NoticeAction {
  const NoticeAction({required this.onPressed, this.label});

  /// The button's word; `null` means the shared Undo.
  final String? label;
  final void Function() onPressed;
}

/// One short message, shown at the top until it goes.
class Notice {
  const Notice({
    required this.id,
    required this.text,
    required this.kind,
    this.action,
  });

  /// Tells this notice from the one that replaces it.
  final int id;
  final String text;
  final NoticeKind kind;
  final NoticeAction? action;
}

/// How long a plain notice stays.
const noticeShort = Duration(seconds: 4);

/// How long a notice with a long text, or with a button, stays.
const noticeLong = Duration(seconds: 7);

/// Texts longer than this get [noticeLong].
const _longText = 60;

/// How long [notice] stays before it goes on its own; `null` when it stays
/// until dismissed: an error, which needs reading, and a notice with a
/// button while a screen reader is on (the lifter needs time to reach it).
Duration? noticeLifetime(Notice notice, {required bool screenReader}) {
  if (notice.kind == NoticeKind.error) return null;
  if (notice.action != null) return screenReader ? null : noticeLong;
  return notice.text.length > _longText ? noticeLong : noticeShort;
}

/// Whether [notice] taps the hand when it appears: only for one with Undo
/// (or another button) and an error, the ones the lifter may act on.
bool noticeTaps(Notice notice) =>
    notice.action != null || notice.kind == NoticeKind.error;
