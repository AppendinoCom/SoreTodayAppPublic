import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/cardio/cardio_segment.dart';
import '../../../domain/cardio/guided_session.dart';
import '../../../domain/cardio/target_range.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/choices/choice_group.dart';
import '../../common/choices/value_row.dart';
import '../../common/option_sheet.dart';
import '../guide_range.dart';
import 'builder_text.dart';

/// The zone spans a part can aim at.
const zoneSpans = <ZoneSpan>[
  (from: 1, to: 1),
  (from: 1, to: 2),
  (from: 2, to: 2),
  (from: 2, to: 3),
  (from: 3, to: 3),
  (from: 3, to: 4),
  (from: 4, to: 4),
  (from: 4, to: 5),
  (from: 5, to: 5),
];

/// [target] aiming at [span]: the effort of its lowest zone, the span up
/// to its top; kind, guide and the rest kept.
CardioTarget withZoneSpan(CardioTarget target, ZoneSpan span) =>
    target.copyWith(effort: effortOfZone(span.from), zoneTo: span.to);

/// The zone span a part aims at, as a row that opens the spans to pick
/// from, each with the range it means for the lifter.
class ZonePicker extends ConsumerWidget {
  const ZonePicker({
    required this.target,
    required this.onChanged,
    this.keyPrefix = 'zone',
    super.key,
  });

  final CardioTarget target;
  final ValueChanged<CardioTarget> onChanged;
  final String keyPrefix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final zones = ref.watch(guideZonesProvider);
    String range(ZoneSpan span) =>
        rangeText(l10n, rangeOfTarget(withZoneSpan(target, span), zones));
    final current = target.zoneSpan;
    return ChoiceGroup(
      children: [
        ValueRow(
          key: Key(keyPrefix),
          label: l10n.builderTarget,
          value: zoneSpanText(l10n, current),
          hint: range(current),
          onTap: () async {
            final picked = await showOptionSheet<ZoneSpan>(
              context,
              title: l10n.builderTarget,
              groups: [
                SheetOptionGroup([
                  for (final span in zoneSpans)
                    SheetOption(
                      span,
                      zoneSpanText(l10n, span),
                      detail: range(span),
                    ),
                ]),
              ],
              selected: {current},
            );
            final span = picked?.firstOrNull;
            if (span != null) onChanged(withZoneSpan(target, span));
          },
        ),
      ],
    );
  }
}
