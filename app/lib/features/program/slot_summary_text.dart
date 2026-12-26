import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/model/slot.dart';
import '../../domain/plan/slot_summary.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/effort_text.dart';
import '../common/formatting.dart';
import 'plan_percent.dart';
import 'plan_text.dart';
import '../common/effort_shown.dart';
import '../../domain/plan/without_effort.dart';

/// A slot's plan in one line (see [describeSlot]), its effort on the
/// lifter's effort scale and its percentages with what they come to.
class SlotSummaryText extends ConsumerWidget {
  const SlotSummaryText(this.slot, {this.style, super.key});

  final Slot slot;
  final TextStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Text(
    unbroken(
      describeSlot(
        AppLocalizations.of(context),
        SlotSummary.of(
          effortShown(context, ref) ? slot : withoutEffortTargets(slot),
        ),
        percent: watchPercentText(ref, AppLocalizations.of(context), slot),
        scale: ref.watch(effortScaleProvider),
      ),
    ),
    style: style,
  );
}
