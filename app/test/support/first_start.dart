import 'package:soretoday/data/onboarding_providers.dart';
import 'package:soretoday/features/today/getting_started_card.dart';
import 'package:soretoday/hosting/hosting.dart';

/// Lets a test open the app straight on its tabs, as on a device that was
/// in use before the first-run setup existed: no setup, and no "Get
/// started" list on Today, even over an empty database.
final pastFirstStart = [
  onboardingNeededProvider.overrideWith((ref) async => false),
  gettingStartedVisibleProvider.overrideWithValue(false),
];

/// [pastFirstStart] in the app alone, without a hosted part, so that the
/// tests of the app say the same in every copy of it.
final skipFirstStart = [
  ...pastFirstStart,
  hostedPartProvider.overrideWithValue(const NoHostedPart()),
];
