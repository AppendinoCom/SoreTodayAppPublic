import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/plan/update/program_version.dart';

void main() {
  test('a later date or a higher number is newer', () {
    expect(isNewerVersion('2026-12-22', than: '2026-01-16'), isTrue);
    expect(isNewerVersion('2026-01-16', than: '2026-12-22'), isFalse);
    expect(isNewerVersion('1.10', than: '1.9'), isTrue);
    expect(isNewerVersion('1.0.1', than: '1.0'), isTrue);
  });

  test('the same version is not newer', () {
    expect(isNewerVersion('2026-12-22', than: '2026-12-22'), isFalse);
    expect(isNewerVersion('1.0', than: '1.0.1'), isFalse);
    expect(isNewerVersion(null, than: null), isFalse);
  });

  test('a program without a version is the older one', () {
    expect(isNewerVersion('2026-12-22', than: null), isTrue);
    expect(isNewerVersion(null, than: '2026-12-22'), isFalse);
  });
}
