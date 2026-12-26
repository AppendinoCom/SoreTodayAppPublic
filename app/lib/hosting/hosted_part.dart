import 'package:material_ui/material_ui.dart';

import '../domain/today/today_hero_state.dart';

/// The seam between this app and what only the hosted one has. The app
/// knows this type and the one file that fills it, `lib/hosted/hosted.dart`;
/// what is behind that file it never names. In a copy without the hosted
/// part the file is there too and fills it with [NoHostedPart].
abstract interface class HostedPart {
  /// What Today shows under its main card, which is about [hero]; an empty
  /// box for nothing.
  Widget todayCard(TodayHeroState hero);

  /// Its rows in Profile, a group of their own; an empty box for none.
  Widget profileSection();
}

/// An app without a hosted part.
class NoHostedPart implements HostedPart {
  const NoHostedPart();

  @override
  Widget todayCard(TodayHeroState hero) => const SizedBox.shrink();

  @override
  Widget profileSection() => const SizedBox.shrink();
}
