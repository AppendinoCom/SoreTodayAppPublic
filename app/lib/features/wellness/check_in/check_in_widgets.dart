import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/check_in_rules.dart';

/// One question of the check-in: its label, a row of five numbered keys
/// and both ends of the scale named under it (docs/WELLNESS.md §6.2).
/// [onChanged] `null` draws it for show only.
class RatingRow extends StatelessWidget {
  const RatingRow({
    required this.id,
    required this.label,
    required this.low,
    required this.high,
    required this.value,
    this.onChanged,
    this.hint,
    super.key,
  });

  /// For the keys: `ci_<id>_<n>`.
  final String id;
  final String label;

  /// `1 none`, `5 very sore`.
  final String low;
  final String high;
  final int? value;
  final ValueChanged<int>? onChanged;

  /// What the screen reader says for the question, when the label is
  /// short (*How rested do you feel?*).
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          label: hint,
          child: Text(label, style: AppText.cardTitleSm.copyWith(color: c.tx)),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (
              var n = CheckInRules.lowestAnswer;
              n <= CheckInRules.highestAnswer;
              n++
            ) ...[
              if (n > CheckInRules.lowestAnswer) const SizedBox(width: 8),
              Expanded(child: _key(context, n)),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Text(low, style: AppText.caption.copyWith(color: c.mu)),
            ),
            Text(high, style: AppText.caption.copyWith(color: c.mu)),
          ],
        ),
      ],
    );
  }

  Widget _key(BuildContext context, int n) {
    final c = context.c;
    final picked = value == n;
    final onChanged = this.onChanged;
    return Semantics(
      button: onChanged != null,
      selected: picked,
      label: '$label $n',
      excludeSemantics: true,
      child: Material(
        color: picked ? c.ac : c.seg,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: ValueKey('ci_${id}_$n'),
          borderRadius: BorderRadius.circular(14),
          onTap: onChanged == null ? null : () => onChanged(n),
          child: SizedBox(
            height: 48,
            child: Center(
              child: Text(
                '$n',
                style: AppText.section.copyWith(
                  color: picked ? c.onAccent : c.tx,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A time of the night to set: its label and the time, or *Set*.
class NightTimeField extends StatelessWidget {
  const NightTimeField({
    required this.label,
    required this.text,
    required this.onTap,
    this.warn = false,
    super.key,
  });

  final String label;
  final String text;
  final VoidCallback onTap;

  /// Ringed while the night it makes asks *Is that right?*.
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Material(
      color: c.seg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: warn ? BorderSide(color: c.am, width: 2) : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppText.secondary.copyWith(color: c.mu)),
              const SizedBox(height: 2),
              Text(text, style: AppText.section.copyWith(color: c.tx)),
            ],
          ),
        ),
      ),
    );
  }
}
