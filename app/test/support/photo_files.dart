import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

/// A valid one-pixel PNG, so that pictures of it decode.
final onePixelPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

/// Lets real file work finish, then the frames that follow it. Each step of
/// a chain of file calls needs its own real wait and frame.
Future<void> settleFiles(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}
