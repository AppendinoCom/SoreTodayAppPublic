import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// What iOS shows when the app asks for access, and the privacy manifest,
/// against what the app does with the data.
void main() {
  final info = File('ios/Runner/Info.plist').readAsStringSync();
  final manifest = File('ios/Runner/PrivacyInfo.xcprivacy').readAsStringSync();

  String textOf(String key) =>
      RegExp('<key>$key</key>\\s*<string>([^<]*)</string>')
          .firstMatch(info)![1]!;

  test('Apple Health: says when the data goes to the account', () {
    expect(
      textOf('NSHealthShareUsageDescription'),
      contains('sleep, heart and activity data only if you turn that on'),
    );
  });

  test('location: the route goes to no server, but may go to Apple '
      'Health', () {
    final text = textOf('NSLocationWhenInUseUsageDescription');
    expect(text, contains('not sent to our server'));
    expect(text, contains('saved to Apple Health'));
  });

  test('the privacy manifest names all a signed-in lifter syncs', () {
    final collected = {
      for (final match in RegExp(
        '<string>NSPrivacyCollectedDataType(?!Purpose)([A-Za-z]+)</string>',
      ).allMatches(manifest))
        match[1],
    };
    expect(collected, {
      'EmailAddress',
      'Name',
      'UserID',
      'OtherUserContent',
      'Fitness',
      'Health',
      // The birth year.
      'OtherDataTypes',
    });
  });
}
