import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The devices the iOS app is offered for. Support for the iPad cannot be
/// taken back once it is in the App Store, so it is not added by accident.
void main() {
  test('the app and its widgets are for iPhone, the watch app for the '
      'watch', () {
    final project = File('ios/Runner.xcodeproj/project.pbxproj')
        .readAsStringSync();
    final families = [
      for (final match in RegExp(
        'TARGETED_DEVICE_FAMILY = "?([0-9,]+)"?;',
      ).allMatches(project))
        match[1],
    ];
    expect(families, isNotEmpty);
    expect(families.toSet(), {'1', '4'});
    expect(
      File('ios/Runner/Info.plist').readAsStringSync(),
      isNot(contains('~ipad')),
    );
  });
}
