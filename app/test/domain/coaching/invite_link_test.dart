import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/coaching/invite_link.dart';

void main() {
  const token = 'Abc_def-123456';

  test('reads the app link and the web page of an invite', () {
    expect(
      parseInviteToken('com.techcloud.soretoday://invite?token=$token'),
      token,
    );
    expect(parseInviteToken('https://soretoday.app/invite/$token'), token);
    expect(parseInviteToken('http://localhost:5173/invite/$token/'), token);
  });

  test('takes nothing else', () {
    expect(parseInviteToken('com.techcloud.soretoday://plan?link=x'), isNull);
    expect(parseInviteToken('com.techcloud.soretoday://invite'), isNull);
    expect(parseInviteToken('https://soretoday.app/p/abcdefghjk'), isNull);
    expect(parseInviteToken('https://soretoday.app/invite/short'), isNull);
    expect(parseInviteToken('ftp://x/invite/$token'), isNull);
  });
}
