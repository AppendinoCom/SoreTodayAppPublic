import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/check_in_rules.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'check_in_draft.dart';

/// The optional typed resting heart rate and HRV, for a night the health
/// store has none of (docs/WELLNESS.md §6.1). Folded into one row until
/// the lifter opens it, or while values are already typed.
class CheckInHeart extends StatefulWidget {
  const CheckInHeart({
    required this.draft,
    required this.askHr,
    required this.askHrv,
    required this.onChanged,
    super.key,
  });

  final CheckInDraft draft;
  final bool askHr;
  final bool askHrv;
  final ValueChanged<CheckInDraft> onChanged;

  @override
  State<CheckInHeart> createState() => _CheckInHeartState();
}

class _CheckInHeartState extends State<CheckInHeart> {
  late var _open =
      widget.draft.restingHr.isNotEmpty || widget.draft.hrv.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    if (!_open) {
      return Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.bd),
        ),
        child: InkWell(
          key: const Key('check_in_heart_open'),
          borderRadius: BorderRadius.circular(16),
          onTap: () => setState(() => _open = true),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
            child: Row(
              children: [
                Icon(Icons.favorite_border_rounded, size: 20, color: c.mu),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.ciHeart,
                    style: AppText.bodySm.copyWith(color: c.tx),
                  ),
                ),
                Text(
                  l10n.ciOptional,
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
                const SizedBox(width: 8),
                Icon(Icons.add_rounded, size: 22, color: c.acd),
              ],
            ),
          ),
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.askHr)
          Expanded(
            child: _field(
              key: const Key('check_in_resting_hr'),
              label: l10n.ciRestingHr,
              unit: l10n.ciBpm,
              text: widget.draft.restingHr,
              outOfRange: _out(
                CheckInProblem.restingHrOutOfRange,
                widget.draft.restingHr,
              ),
              range: l10n.ciRange(
                CheckInRules.lowestRestingHr,
                CheckInRules.highestRestingHr,
              ),
              decimals: false,
              onChanged: (v) =>
                  widget.onChanged(widget.draft.copyWith(restingHr: v)),
            ),
          ),
        if (widget.askHr && widget.askHrv) const SizedBox(width: 12),
        if (widget.askHrv)
          Expanded(
            child: _field(
              key: const Key('check_in_hrv'),
              label: l10n.ciHrv,
              unit: l10n.ciMs,
              text: widget.draft.hrv,
              outOfRange: _out(CheckInProblem.hrvOutOfRange, widget.draft.hrv),
              range: l10n.ciRange(
                CheckInRules.lowestHrv,
                CheckInRules.highestHrv,
              ),
              decimals: true,
              onChanged: (v) => widget.onChanged(widget.draft.copyWith(hrv: v)),
            ),
          ),
      ],
    );
  }

  /// Whether [problem] applies to what is typed; nothing before a number
  /// is there.
  bool _out(CheckInProblem problem, String typed) {
    if (typed.trim().isEmpty) return false;
    final checkIn = widget.draft
        .copyWith(soreness: 1, rested: 1, stress: 1)
        .toCheckIn(DateTime.utc(2000));
    if (checkIn == null) return false;
    return !widget.draft.typedValid ||
        checkInProblems(checkIn).contains(problem);
  }

  Widget _field({
    required Key key,
    required String label,
    required String unit,
    required String text,
    required bool outOfRange,
    required String range,
    required bool decimals,
    required ValueChanged<String> onChanged,
  }) => TextFormField(
    key: key,
    initialValue: text,
    keyboardType: TextInputType.numberWithOptions(decimal: decimals),
    inputFormatters: [
      FilteringTextInputFormatter.allow(
        RegExp(decimals ? r'[0-9.,]' : '[0-9]'),
      ),
    ],
    decoration: InputDecoration(
      labelText: label,
      suffixText: unit,
      helperText: outOfRange ? null : range,
      errorText: outOfRange ? range : null,
    ),
    onChanged: onChanged,
  );
}
