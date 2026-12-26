import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/week_planner/activity_picks.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/choices/choice_group.dart';
import '../common/option_sheet.dart';
import 'activity_picks_provider.dart';
import 'activity_text.dart';

/// What to plan: the activities the lifter actually does, most likely
/// first, one row each with a tick on the chosen one; under them one row,
/// "More activities", opens everything else the app knows. One picked
/// from there joins the rows. Each row's key is `act_pick_<key>`.
class ActivityWhat extends ConsumerStatefulWidget {
  const ActivityWhat({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final ActivityPick selected;
  final ValueChanged<ActivityPick> onChanged;

  @override
  ConsumerState<ActivityWhat> createState() => _ActivityWhatState();
}

class _ActivityWhatState extends ConsumerState<ActivityWhat> {
  /// The pick the sheet opened with: kept among the rows while it is open.
  late final ActivityPick _opened = widget.selected;

  /// Picked from "More activities": kept among the rows too.
  ActivityPick? _fromMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final choices = activityChoices(
      ref.watch(pickSignalsProvider),
      current: _opened,
    );
    final rows = [
      ...choices.top,
      if (_fromMore case final extra? when !choices.top.contains(extra)) extra,
    ];
    return ChoiceGroup(
      children: [
        for (final pick in rows)
          _PickRow(
            key: ValueKey('act_pick_${pick.key}'),
            label: pickText(l10n, pick),
            icon: pickIcon(pick),
            isSelected: pick == widget.selected,
            onTap: () => widget.onChanged(pick),
          ),
        _MoreRow(
          key: const ValueKey('act_more'),
          label: l10n.paMore,
          onTap: () => _openMore(l10n, [
            for (final p in choices.more)
              if (!rows.contains(p)) p,
          ]),
        ),
      ],
    );
  }

  Future<void> _openMore(AppLocalizations l10n, List<ActivityPick> more) async {
    final picked = await showOptionSheet<ActivityPick>(
      context,
      title: l10n.paMoreTitle,
      selected: {widget.selected},
      groups: [
        if (more.any((p) => p.modality == null))
          SheetOptionGroup(title: l10n.paMoreOther, [
            for (final p in more)
              if (p.modality == null) _option(l10n, p),
          ]),
        if (more.any((p) => p.modality != null))
          SheetOptionGroup(title: l10n.paMoreCardio, [
            for (final p in more)
              if (p.modality != null) _option(l10n, p),
          ]),
      ],
    );
    final pick = picked?.firstOrNull;
    if (pick == null || !mounted) return;
    setState(() => _fromMore = pick);
    widget.onChanged(pick);
  }

  SheetOption<ActivityPick> _option(AppLocalizations l10n, ActivityPick p) =>
      SheetOption(
        p,
        pickText(l10n, p),
        leading: Icon(pickIcon(p), size: 22, color: context.c.mu),
      );
}

class _PickRow extends StatelessWidget {
  const _PickRow({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Row(
              children: [
                Icon(icon, size: 22, color: isSelected ? c.ac : c.mu),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodyLg.copyWith(
                      color: c.tx,
                      fontWeight: isSelected ? FontWeight.w600 : null,
                    ),
                  ),
                ),
                SizedBox(
                  width: 22,
                  child: isSelected
                      ? Icon(Icons.check_rounded, size: 22, color: c.ac)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MoreRow extends StatelessWidget {
  const _MoreRow({required this.label, required this.onTap, super.key});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
            child: Row(
              children: [
                Icon(Icons.more_horiz_rounded, size: 22, color: c.mu),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodyLg.copyWith(color: c.acd),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.li),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
