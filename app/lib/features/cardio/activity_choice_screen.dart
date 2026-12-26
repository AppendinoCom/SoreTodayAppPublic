import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../common/glass/glass.dart';
import 'activity_tiles.dart';

/// Every cardio activity to start freely, as tiles: what the current gym
/// has first, then what needs no equipment, then the rest. A tap opens
/// the activity's start sheet.
class ActivityChoiceScreen extends StatelessWidget {
  const ActivityChoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.cardioChooseActivity)),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => ListView(
          key: const Key('cardio_choose_list'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32).underBars(context),
          children: const [ActivityTiles(showAll: true)],
        ),
      ),
    );
  }
}
