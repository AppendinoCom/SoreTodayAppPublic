import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/features/common/notice/notice_logic.dart';

Notice _notice(
  NoticeKind kind, {
  String text = 'Skull Crusher removed',
  bool action = false,
}) => Notice(
  id: 0,
  text: text,
  kind: kind,
  action: action ? NoticeAction(onPressed: () {}) : null,
);

void main() {
  test('a plain notice goes after a short while, a long one later', () {
    expect(
      noticeLifetime(_notice(NoticeKind.success), screenReader: false),
      noticeShort,
    );
    expect(
      noticeLifetime(
        _notice(NoticeKind.info, text: 'x' * 80),
        screenReader: false,
      ),
      noticeLong,
    );
  });

  test('a notice with Undo stays longer, and stays for a screen reader', () {
    final undo = _notice(NoticeKind.undo, action: true);
    expect(noticeLifetime(undo, screenReader: false), noticeLong);
    expect(noticeLifetime(undo, screenReader: true), isNull);
  });

  test('an error stays until dismissed', () {
    expect(
      noticeLifetime(_notice(NoticeKind.error), screenReader: false),
      isNull,
    );
  });

  test('only a notice to act on taps the hand', () {
    expect(noticeTaps(_notice(NoticeKind.undo, action: true)), isTrue);
    expect(noticeTaps(_notice(NoticeKind.success, action: true)), isTrue);
    expect(noticeTaps(_notice(NoticeKind.error)), isTrue);
    expect(noticeTaps(_notice(NoticeKind.success)), isFalse);
    expect(noticeTaps(_notice(NoticeKind.info)), isFalse);
  });
}
