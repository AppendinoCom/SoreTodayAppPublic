import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/rest/rest_alerts_offer.dart';
import 'package:soretoday/domain/sync/sync_scope.dart';

void main() {
  test('offered once, with the timer on, while the app may not notify', () {
    expect(
      shouldOfferRestAlerts(
        wasAsked: false,
        timerEnabled: true,
        isGranted: false,
      ),
      isTrue,
    );
    for (final (asked, timer, granted) in [
      (true, true, false),
      (false, false, false),
      (false, true, true),
    ]) {
      expect(
        shouldOfferRestAlerts(
          wasAsked: asked,
          timerEnabled: timer,
          isGranted: granted,
        ),
        isFalse,
      );
    }
  });

  test('the answer stays on the device that gave it', () {
    expect(deviceOnlySettings, contains(restAlertsAskedKey));
  });
}
