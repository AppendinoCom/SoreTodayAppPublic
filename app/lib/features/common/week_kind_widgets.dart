import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/model/week_kind.dart';
import '../../l10n/generated/app_localizations.dart';
import 'stats/stats_widgets.dart';

/// The name of a week kind: `Normal`, `Intro`, `Deload`.
String weekKindName(AppLocalizations l10n, WeekKind kind) => switch (kind) {
  WeekKind.normal => l10n.weekKindNormal,
  WeekKind.intro => l10n.weekKindIntro,
  WeekKind.deload => l10n.weekKindDeload,
};

/// Under a past workout of an easy week: it did not count as progress.
/// `null` for a normal week.
String? weekKindHistoryNote(AppLocalizations l10n, WeekKind kind) =>
    switch (kind) {
      WeekKind.normal => null,
      WeekKind.intro => l10n.historyIntroWeekNote,
      WeekKind.deload => l10n.historyDeloadWeekNote,
    };

/// One line on what a week kind does to the workout and to progress.
String weekKindHelp(AppLocalizations l10n, WeekKind kind) => switch (kind) {
  WeekKind.normal => l10n.weekKindNormalHelp,
  WeekKind.intro => l10n.weekKindIntroHelp,
  WeekKind.deload => l10n.weekKindDeloadHelp,
};

/// The colour a week kind is marked with: purple for an intro, blue for a
/// deload.
(Color, Color) weekKindColors(BuildContext context, WeekKind kind) {
  final c = context.c;
  return kind == WeekKind.intro ? (c.pu, c.pul) : (c.bl, c.bll);
}

IconData weekKindIcon(WeekKind kind) =>
    kind == WeekKind.intro ? Icons.school_outlined : Icons.south_east_rounded;

/// `Intro` or `Deload` as a small pill; nothing for a normal week.
class WeekKindBadge extends StatelessWidget {
  const WeekKindBadge(this.kind, {super.key});

  final WeekKind kind;

  @override
  Widget build(BuildContext context) {
    if (!kind.isEasy) return const SizedBox.shrink();
    final (color, tint) = weekKindColors(context, kind);
    return InfoPill(
      weekKindName(AppLocalizations.of(context), kind),
      key: Key('week_kind_badge_${kind.name}'),
      color: color,
      tint: tint,
      icon: weekKindIcon(kind),
    );
  }
}

/// The three kinds side by side, with a line on what the picked one does.
/// [hint], when given, sits under it (the week looks like a deload).
class WeekKindPicker extends StatelessWidget {
  const WeekKindPicker({
    required this.selected,
    required this.onChanged,
    this.hint,
    super.key,
  });

  final WeekKind selected;
  final ValueChanged<WeekKind> onChanged;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Column(
      key: const Key('week_kind_picker'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.weekKindTitle,
          style: AppText.caption.copyWith(
            color: c.mu,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        SegmentedPicker<WeekKind>(
          values: WeekKind.values,
          selected: selected,
          onChanged: onChanged,
          labelOf: (kind) => weekKindName(l10n, kind),
        ),
        const SizedBox(height: 6),
        Text(
          weekKindHelp(l10n, selected),
          key: const Key('week_kind_help'),
          style: AppText.caption.copyWith(color: c.mu),
        ),
        if (hint != null) ...[
          const SizedBox(height: 4),
          Text(hint!, style: AppText.caption.copyWith(color: c.acd)),
        ],
      ],
    );
  }
}

/// Asks what week [week] is for, starting from [current]. Gives back the
/// kind picked, or `null` when the sheet was left. [hint] as on
/// [WeekKindPicker].
Future<WeekKind?> showWeekKindSheet(
  BuildContext context, {
  required String title,
  required WeekKind current,
  String? hint,
}) => showModalBottomSheet<WeekKind>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) =>
      _WeekKindSheet(title: title, current: current, hint: hint),
);

class _WeekKindSheet extends StatefulWidget {
  const _WeekKindSheet({required this.title, required this.current, this.hint});

  final String title;
  final WeekKind current;
  final String? hint;

  @override
  State<_WeekKindSheet> createState() => _WeekKindSheetState();
}

class _WeekKindSheetState extends State<_WeekKindSheet> {
  late var _kind = widget.current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: AppText.cardTitle.copyWith(color: c.tx)),
            const SizedBox(height: 14),
            WeekKindPicker(
              selected: _kind,
              hint: _kind == WeekKind.normal ? widget.hint : null,
              onChanged: (kind) => setState(() => _kind = kind),
            ),
            const SizedBox(height: 18),
            FilledButton(
              key: const Key('week_kind_done'),
              onPressed: () => Navigator.of(context).pop(_kind),
              child: Text(l10n.editDone),
            ),
          ],
        ),
      ),
    );
  }
}
