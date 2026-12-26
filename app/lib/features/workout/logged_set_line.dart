import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'set_fields.dart';

/// A logged set folded to one line: its tag, what was done and the tick.
/// A tap on the line opens the set's fields again; a tap on the tick takes
/// the set back.
class LoggedSetLine extends StatelessWidget {
  const LoggedSetLine({
    required this.label,
    required this.tagColor,
    required this.text,
    required this.onExpand,
    required this.onUnlog,
    this.isRecord = false,
    this.lastTime,
    super.key,
  });

  /// The set is a personal record: a medal before the tick.
  final bool isRecord;

  /// The tag of the row: `W1`, `2`, `D1`...
  final String label;
  final Color tagColor;

  /// What was done: `80 kg × 8 · RIR 2`.
  final String text;

  /// What was done in the set last time, where the table has a column for
  /// it; `null` where it has none.
  final String? lastTime;
  final VoidCallback onExpand;

  /// `null` where the set cannot be taken back (a finished workout).
  final VoidCallback? onUnlog;

  static const _tick = 30.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final colors = Theme.of(context).extension<SetColors>()!;
    return Container(
      key: const ValueKey('logged_set_line'),
      margin: const EdgeInsets.only(top: 4),
      decoration: BoxDecoration(
        color: colors.done.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.option),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onExpand,
          borderRadius: BorderRadius.circular(AppRadii.option),
          child: Semantics(
            button: true,
            label: l10n.editLoggedSet,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              child: Row(
                children: [
                  SetTag(label: label, color: tagColor, height: 26),
                  const SizedBox(width: SetColumns.gap),
                  Expanded(
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodySm.copyWith(
                        color: c.tx,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  if (lastTime case final last?)
                    Expanded(
                      child: Text(
                        last,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(color: c.mu),
                      ),
                    ),
                  // In line with the rows that still have their fields.
                  if (lastTime != null)
                    const SizedBox(
                      width:
                          SetColumns.fields +
                          SetColumns.gap +
                          SetColumns.check -
                          _tick,
                    ),
                  if (isRecord) ...[
                    const SizedBox(width: SetColumns.gap),
                    const RecordMedal(),
                  ],
                  const SizedBox(width: SetColumns.gap),
                  SetCheckButton(
                    isLogged: true,
                    tooltip: l10n.unlogSet,
                    onTap: onUnlog,
                    dimension: _tick,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The medal of a set that is a personal record, folded or open. The
/// tooltip is what VoiceOver reads, once.
class RecordMedal extends StatelessWidget {
  const RecordMedal({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Tooltip(
      message: l10n.liveRecordMedal,
      child: Icon(
        Icons.emoji_events_rounded,
        key: const ValueKey('set_record_medal'),
        size: 18,
        color: context.c.am,
      ),
    );
  }
}
