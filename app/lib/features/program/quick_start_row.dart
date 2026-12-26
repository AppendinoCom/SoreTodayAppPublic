import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../cardio/cardio_labels.dart' as cardio;
import '../cardio/cardio_today_providers.dart';
import '../common/day_advice_view.dart';
import '../generate/generate_controller.dart';
import '../generate/smart_labels.dart';
import 'routines/routine_actions.dart';

/// Three quick ways to train from the top of the Workouts tab: an empty
/// workout, the Smart workout made for today, and cardio. Each says in one
/// line what it would start, or that today is covered.
class QuickStartRow extends ConsumerWidget {
  const QuickStartRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return QuickTiles(
      tiles: [
        QuickTile(
          key: const ValueKey('quick_empty'),
          icon: Icons.add_rounded,
          label: l10n.quickEmpty,
          caption: l10n.quickEmptyCaption,
          color: c.acd,
          tint: c.acl,
          onTap: () => startFreeWorkout(context, ref),
        ),
        QuickTile(
          key: const ValueKey('quick_smart'),
          icon: Icons.auto_awesome_rounded,
          label: l10n.quickSmart,
          caption: _smartCaption(l10n, ref),
          captionColor: c.acd,
          color: c.acd,
          tint: c.acl,
          onTap: () => context.push(generateRoute),
        ),
        QuickTile(
          key: const ValueKey('quick_cardio'),
          icon: Icons.directions_run_rounded,
          label: l10n.quickCardio,
          caption: _cardioCaption(l10n, ref),
          color: c.bl,
          tint: c.bll,
          onTap: () => context.push(cardioRoute),
        ),
      ],
    );
  }

  /// The Smart workout for today (`Push · 45 min`) once it is made; else,
  /// as on the screens these open, whether today is still to train.
  static String _smartCaption(AppLocalizations l10n, WidgetRef ref) {
    final entry = ref.watch(smartEntryProvider);
    if (entry is! SmartForToday) return adviceCaption(l10n, entry.advice);
    final workout = ref.watch(generateProvider)?.workout;
    if (workout == null || workout.picks.isEmpty) {
      return adviceCaption(l10n, entry.advice);
    }
    return l10n.quickSmartCaption(
      sessionTitle(l10n, workout),
      workout.estimatedMinutes,
    );
  }

  /// Today's cardio suggestion (`Easy · Ride`), or where today stands.
  static String _cardioCaption(AppLocalizations l10n, WidgetRef ref) {
    final entry = ref.watch(cardioTodayProvider);
    final suggestion = ref.watch(todayCardioSuggestionProvider);
    if (entry is! CardioForToday || suggestion == null) {
      return adviceCaption(l10n, entry.advice);
    }
    return cardio.sessionTitle(l10n, suggestion.session);
  }
}

/// One quick start: an icon on top, a label and one line under it.
class QuickTile extends StatelessWidget {
  const QuickTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.tint,
    required this.onTap,
    this.caption,
    this.captionColor,
    super.key,
  });

  final IconData icon;
  final String label;

  /// What it would start, under the label; its line is kept even without
  /// one, so tiles side by side stay alike.
  final String? caption;
  final Color? captionColor;
  final Color color;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      label: [label, ?caption].join(', '),
      excludeSemantics: true,
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: BorderSide(color: c.bd),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _IconBox(icon: icon, color: color, tint: tint),
                const SizedBox(height: 10),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
                const SizedBox(height: 2),
                Text(
                  // A no-break space keeps the line when there is nothing.
                  caption ?? ' ',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption.copyWith(color: captionColor ?? c.mu),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox({required this.icon, required this.color, required this.tint});

  final IconData icon;
  final Color color;
  final Color tint;

  @override
  Widget build(BuildContext context) => Container(
    width: 34,
    height: 34,
    decoration: BoxDecoration(
      color: tint,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Icon(icon, size: 20, color: color),
  );
}

/// Tiles side by side, all as tall as the tallest, whatever their text and
/// the text size.
class QuickTiles extends StatelessWidget {
  const QuickTiles({required this.tiles, super.key});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, tile) in tiles.indexed) ...[
            if (index > 0) const SizedBox(width: 8),
            Expanded(child: tile),
          ],
        ],
      ),
    ),
  );
}
