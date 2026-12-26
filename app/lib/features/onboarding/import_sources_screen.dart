import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'history_sources.dart';
import '../common/glass/glass.dart';

/// "Import from another app" outside the first start: the same choice of
/// apps, from Today and Settings.
class ImportSourcesScreen extends StatelessWidget {
  const ImportSourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.srcScreenTitle)),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28).underBars(context),
          children: [
            Text(
              l10n.srcScreenHint,
              style: AppText.bodySm.copyWith(color: c.mu),
            ),
            const SizedBox(height: 18),
            HistorySources(
              showsResultSheet: true,
              doneAction: Builder(
                builder: (context) => FilledButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(l10n.settingsDataDone),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
