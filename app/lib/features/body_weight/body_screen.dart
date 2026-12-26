import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/health/health_providers.dart';

import '../../l10n/generated/app_localizations.dart';
import 'measurements_tab.dart';
import 'photos_tab.dart';
import 'weigh_in_sheet.dart';
import 'weight_tab.dart';
import '../common/glass/glass.dart';

/// The lifter's body: weight, measurements and progress photos.
class BodyScreen extends ConsumerStatefulWidget {
  const BodyScreen({super.key});

  @override
  ConsumerState<BodyScreen> createState() => _BodyScreenState();
}

class _BodyScreenState extends ConsumerState<BodyScreen>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 3, vsync: this);

  @override
  void initState() {
    super.initState();
    // What a scale saved to the health store since the last read.
    ref.read(healthBodyImporterProvider).run();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(l10n.bodyAreaTitle),
        actions: [
          ListenableBuilder(
            listenable: _tabs,
            builder: (context, _) => _tabs.index != 0
                ? const SizedBox.shrink()
                : IconButton(
                    key: const Key('body_goal'),
                    tooltip: l10n.bodyGoalTitle,
                    onPressed: () => showGoalSheet(context),
                    icon: const Icon(Icons.flag_outlined),
                  ),
          ),
          const SizedBox(width: 4),
        ],
        bottom: TabBar(
          controller: _tabs,
          // Narrow side padding so "Measurements" fits on a phone.
          labelPadding: const EdgeInsets.symmetric(horizontal: 4),
          tabs: [
            Tab(key: const Key('body_tab_weight'), text: l10n.bodyTabWeight),
            Tab(
              key: const Key('body_tab_measurements'),
              text: l10n.bodyTabMeasurements,
            ),
            Tab(key: const Key('body_tab_photos'), text: l10n.bodyTabPhotos),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: const [WeightTab(), MeasurementsTab(), PhotosTab()],
      ),
    );
  }
}
