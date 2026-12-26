import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/model/effort_tracking.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/effort_shown.dart';
import '../../common/stats/stats_widgets.dart';
import 'editor_parts.dart';

/// Whether a program or standalone routine tracks effort (RIR or RPE):
/// as the app's setting says, or on or off whatever it says.
class EffortTrackingPicker extends ConsumerWidget {
  const EffortTrackingPicker({
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// `null` follows the setting.
  final EffortTracking? value;
  final ValueChanged<EffortTracking?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final setting = ref.watch(trackEffortProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(l10n.planEffortLabel),
        SegmentedPicker<EffortTracking?>(
          values: const [null, EffortTracking.on, EffortTracking.off],
          selected: value,
          onChanged: onChanged,
          keyOf: (value) => Key('plan_effort_${value?.name ?? 'setting'}'),
          labelOf: (value) => switch (value) {
            null => l10n.planEffortSetting,
            EffortTracking.on => l10n.planEffortOn,
            EffortTracking.off => l10n.planEffortOff,
          },
          height: 40,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
          child: Text(switch (value) {
            null =>
              setting
                  ? l10n.planEffortSettingOnHelp
                  : l10n.planEffortSettingOffHelp,
            EffortTracking.on => l10n.planEffortOnHelp,
            EffortTracking.off => l10n.planEffortOffHelp,
          }, style: AppText.caption.copyWith(color: context.c.mu)),
        ),
      ],
    );
  }
}
