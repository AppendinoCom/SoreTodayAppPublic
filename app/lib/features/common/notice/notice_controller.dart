import 'dart:async';

import 'package:flutter/foundation.dart';

import 'notice_logic.dart';

/// Holds the one notice on screen. A new notice replaces the one shown, so
/// the Undo of the replaced one is gone with it: the lifter acts on what
/// they see last, never on a queue.
class NoticeController extends ChangeNotifier {
  Notice? _current;
  Timer? _timer;
  int _nextId = 0;
  bool _held = false;

  /// Whether a screen reader is on; the layer keeps this up to date.
  bool screenReader = false;

  /// The notice on screen, if any.
  Notice? get current => _current;

  /// Shows [text] as a notice of [kind], with at most one [action].
  void show(
    String text, {
    NoticeKind kind = NoticeKind.success,
    NoticeAction? action,
  }) {
    _current = Notice(id: _nextId++, text: text, kind: kind, action: action);
    _held = false;
    _restartTimer();
    notifyListeners();
  }

  /// That something was removed, with Undo bringing it back.
  void undo(String text, {required void Function() onUndo}) => show(
    text,
    kind: NoticeKind.undo,
    action: NoticeAction(onPressed: onUndo),
  );

  /// Something did not go through; stays until dismissed.
  void error(String text) => show(text, kind: NoticeKind.error);

  /// A hint or a fact to know now.
  void info(String text) => show(text, kind: NoticeKind.info);

  /// Takes the notice away; with [id], only if that one is still shown.
  void dismiss({int? id}) {
    if (_current == null || (id != null && _current!.id != id)) return;
    _timer?.cancel();
    _current = null;
    notifyListeners();
  }

  /// Keeps the notice while the lifter holds it (drags it).
  void hold() {
    _held = true;
    _timer?.cancel();
  }

  /// Lets a held notice go on its way again, with its full time.
  void release() {
    if (!_held) return;
    _held = false;
    _restartTimer();
  }

  /// Runs the action of notice [id] and takes the notice away.
  void act(int id) {
    final notice = _current;
    if (notice == null || notice.id != id) return;
    dismiss(id: id);
    notice.action?.onPressed();
  }

  void _restartTimer() {
    _timer?.cancel();
    final notice = _current;
    if (notice == null) return;
    final lifetime = noticeLifetime(notice, screenReader: screenReader);
    if (lifetime == null) return;
    _timer = Timer(lifetime, () => dismiss(id: notice.id));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
