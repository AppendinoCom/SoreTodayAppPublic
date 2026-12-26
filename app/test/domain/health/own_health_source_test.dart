import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/health/health_store.dart';

void main() {
  test('the app knows its own samples from either of its iPhone builds', () {
    expect(isOwnHealthSource('com.techcloud.soretoday'), isTrue);
    expect(isOwnHealthSource('com.techcloud.soretoday.watchkitapp'), isTrue);
    expect(isOwnHealthSource('com.soretoday.app'), isTrue);
    expect(isOwnHealthSource('com.soretoday.app.watchkitapp'), isTrue);
  });

  test('samples of other apps are not its own', () {
    expect(isOwnHealthSource('com.apple.health.1A2B'), isFalse);
    expect(isOwnHealthSource('com.techcloud.soretodayplus'), isFalse);
    expect(isOwnHealthSource(''), isFalse);
  });
}
