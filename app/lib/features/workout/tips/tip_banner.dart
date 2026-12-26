import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/model/week_kind.dart';
import '../../../domain/tips/tip_history.dart' show deloadRir;
import '../../../domain/workout_sheet.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/effort_text.dart';
import '../workout_controller.dart';
import 'tip_providers.dart';

/// What the tips have to say about an exercise as a whole, once, above its
/// sets: that the day is a deload, or that the lifter is back after a
/// break. Nothing otherwise, and nothing once the exercise is settled.
class ExerciseTipBanner extends ConsumerWidget {
  const ExerciseTipBanner({
    required this.workoutId,
    required this.sheet,
    super.key,
  });

  final String workoutId;
  final ExerciseSheet sheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (sheet.isSettled) return const SizedBox.shrink();
    final tips = ref.watch(
      sheetTipsProvider((workoutId: workoutId, sheetKey: sheet.key)),
    );
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final breakDays = tips.breakDays;
    final easyWeek = tips.easyWeek;
    if (easyWeek != null) {
      return _Banner(
        key: Key('easy_week_banner_${easyWeek.name}'),
        icon: easyWeek == WeekKind.deload
            ? Icons.south_east_rounded
            : Icons.school_outlined,
        tint: c.bl,
        text: easyWeekBannerText(
          l10n,
          easyWeek,
          tips.deloadRir,
          ref.watch(effortScaleProvider),
        ),
      );
    }
    // The Readiness banner at the top says no weight goes up today.
    final marked = ref.watch(
      workoutProvider(workoutId)
          .select((view) => view.value?.workout.readiness != null),
    );
    if (breakDays != null && !marked) {
      return _Banner(
        icon: Icons.event_repeat_rounded,
        tint: c.am,
        text: l10n.tipBreakBanner(breakDays),
      );
    }
    return const SizedBox.shrink();
  }
}

/// What the banner of an intro or a deload week says: which it is, and
/// the plan's effort target, when it sets one, as a limit not to pass. A
/// target too hard for the week (a deload marked on a week planned to
/// failure, say) is left out: the suggestions already go lighter.
String easyWeekBannerText(
  AppLocalizations l10n,
  WeekKind kind,
  num? rir,
  EffortScale scale,
) {
  final deload = kind == WeekKind.deload;
  if (rir == null || rir < (deload ? deloadRir : 1)) {
    return deload ? l10n.tipDeloadBannerPlain : l10n.tipIntroBannerPlain;
  }
  final value = effortNumber(l10n, scale, rir);
  return switch ((scale, deload)) {
    (EffortScale.rir, true) => l10n.tipDeloadBanner(value),
    (EffortScale.rpe, true) => l10n.tipDeloadBannerRpe(value),
    (EffortScale.rir, false) => l10n.tipIntroBanner(value),
    (EffortScale.rpe, false) => l10n.tipIntroBannerRpe(value),
  };
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.icon,
    required this.tint,
    required this.text,
    super.key,
  });

  final IconData icon;
  final Color tint;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 10, 6, 0),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: tint),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppText.caption.copyWith(
                color: context.c.tx,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
