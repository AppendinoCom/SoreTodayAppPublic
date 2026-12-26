import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/free_cardio_providers.dart';
import '../../data/gym_providers.dart';
import '../../domain/cardio/activity_choice.dart';
import '../../domain/cardio/cardio_modality.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/choices/tile_grid.dart';
import 'cardio_labels.dart';
import 'start_sheet.dart';

/// The activities to start, as tiles three to a row: what the current
/// gym has, then what needs no equipment; the rest (machines this gym
/// lacks) behind More activities. A tap opens the activity's start sheet.
class ActivityTiles extends ConsumerStatefulWidget {
  const ActivityTiles({this.showAll = false, super.key});

  /// Shows the activities the gym lacks from the start.
  final bool showAll;

  @override
  ConsumerState<ActivityTiles> createState() => _ActivityTilesState();
}

class _ActivityTilesState extends ConsumerState<ActivityTiles> {
  late bool _all = widget.showAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = ref.watch(activityOptionsProvider);
    final gym = ref.watch(activeGymProvider);
    // Loaded here so a start sheet opens on the last choice.
    ref.watch(lastStartChoicesProvider);
    ref.watch(lastSessionGoalsProvider);
    final hasMore = options.any((o) => _isMore(o.group));
    return Column(
      key: const Key('cardio_activity_tiles'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in ActivityGroup.values)
          if ((!_isMore(group) || _all) &&
              options.any((o) => o.group == group)) ...[
            _GroupHead(switch (group) {
              ActivityGroup.atGym =>
                gym == null
                    ? l10n.cardioGroupMachines
                    : l10n.cardioGroupAtGym(gym.name),
              ActivityGroup.noEquipment => l10n.cardioGroupNoEquipment,
              ActivityGroup.elsewhere => l10n.cardioGroupElsewhere,
              ActivityGroup.skipped => l10n.cardioGroupSkipped,
            }),
            TileGrid<CardioModality>(
              items: [
                for (final o in options)
                  if (o.group == group)
                    TileGridItem(
                      key: Key('cardio_choose_${o.modality.id}'),
                      value: o.modality,
                      label: modalityLabel(l10n, o.modality),
                      icon: Icon(modalityIcon(o.modality), size: 24),
                      muted: _isMore(group),
                    ),
              ],
              onTap: (modality) => showCardioStartSheet(context, modality),
            ),
            const SizedBox(height: 8),
          ],
        if (hasMore)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const Key('cardio_more_activities'),
              icon: Icon(
                _all ? Icons.expand_less_rounded : Icons.expand_more_rounded,
              ),
              label: Text(
                _all ? l10n.cardioFewerActivities : l10n.cardioMoreActivities,
              ),
              onPressed: () => setState(() => _all = !_all),
            ),
          ),
      ],
    );
  }
}

/// Groups shown only after "More activities".
bool _isMore(ActivityGroup group) =>
    group == ActivityGroup.elsewhere || group == ActivityGroup.skipped;

class _GroupHead extends StatelessWidget {
  const _GroupHead(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
    child: Text(title, style: AppText.section.copyWith(color: context.c.tx)),
  );
}
