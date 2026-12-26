import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../program/program.dart' show IconTile, SurfaceCard;
import '../settings_widgets.dart';

/// The Workouts card of the focus choice (docs/APP_FOCUS.md 2.2, P2): what
/// it is, and while picked three points and the Wellness switch under it.
/// [keepWording] names that switch *Keep the Wellness tab*, as on the way
/// back from Wellness focus (P4).
class WorkoutsFocusCard extends StatelessWidget {
  const WorkoutsFocusCard({
    required this.selected,
    required this.wellness,
    required this.onTap,
    required this.onWellness,
    this.current = false,
    this.keepWording = false,
    super.key,
  });

  final bool selected;
  final bool current;
  final bool wellness;
  final bool keepWording;
  final VoidCallback onTap;
  final ValueChanged<bool> onWellness;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return FocusCard(
      key: const Key('focus_card_workouts'),
      icon: Icons.event_note_rounded,
      color: c.acd,
      tint: c.acl,
      title: l10n.fcWorkouts,
      hint: l10n.fcWorkoutsHint,
      selected: selected,
      current: current,
      onTap: onTap,
      points: [
        (Icons.event_note_rounded, l10n.fcWorkoutsPrograms),
        (Icons.auto_awesome_rounded, l10n.fcWorkoutsSmart),
        (Icons.insights_rounded, l10n.fcWorkoutsProgress),
      ],
      extra: _WellnessSwitch(
        on: wellness,
        title: keepWording ? l10n.fcKeepWellness : l10n.fcAlsoWellness,
        hint: keepWording ? l10n.fcKeepWellnessHint : l10n.fcAlsoWellnessHint,
        onChanged: onWellness,
      ),
    );
  }
}

/// The Wellness card of the focus choice.
class WellnessFocusCard extends StatelessWidget {
  const WellnessFocusCard({
    required this.selected,
    required this.onTap,
    this.current = false,
    super.key,
  });

  final bool selected;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return FocusCard(
      key: const Key('focus_card_wellness'),
      icon: Icons.speed_rounded,
      color: c.pu,
      tint: c.pul,
      title: l10n.fcWellness,
      hint: l10n.fcWellnessHint,
      selected: selected,
      current: current,
      onTap: onTap,
      points: [
        (Icons.bedtime_outlined, l10n.fcWellnessSleep),
        (Icons.favorite_outline_rounded, l10n.fcWellnessReadiness),
        (Icons.check_rounded, l10n.fcWellnessCheckIn),
      ],
    );
  }
}

/// A large card to pick: an icon, a title with *Current* when it is the
/// focus now, a line, a radio, and while picked its points and [extra].
class FocusCard extends StatelessWidget {
  const FocusCard({
    required this.icon,
    required this.color,
    required this.tint,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
    required this.points,
    this.current = false,
    this.extra,
    super.key,
  });

  final IconData icon;
  final Color color;
  final Color tint;
  final String title;
  final String hint;
  final bool selected;
  final bool current;
  final VoidCallback onTap;
  final List<(IconData, String)> points;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final extra = this.extra;
    return Semantics(
      button: true,
      selected: selected,
      child: SurfaceCard(
        onTap: onTap,
        borderColor: selected ? c.ac : null,
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _head(context),
            if (selected) ...[
              const SizedBox(height: 10),
              for (final (icon, text) in points) _point(context, icon, text),
              if (extra != null) ...[Divider(height: 22, color: c.bd), extra],
            ],
          ],
        ),
      ),
    );
  }

  Widget _head(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconTile(icon, color: color, tint: tint),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(title, style: AppText.cardTitle.copyWith(color: c.tx)),
                  if (current) SettingsPill(l10n.fcCurrent),
                ],
              ),
              const SizedBox(height: 2),
              Text(hint, style: AppText.secondary.copyWith(color: c.mu)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Icon(
          selected
              ? Icons.radio_button_checked_rounded
              : Icons.radio_button_off_rounded,
          color: selected ? c.ac : c.li,
        ),
      ],
    );
  }

  Widget _point(BuildContext context, IconData icon, String text) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(left: 54, top: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: c.acd),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: AppText.caption.copyWith(color: c.mu)),
          ),
        ],
      ),
    );
  }
}

/// The Wellness switch under Workouts; the whole row is the switch.
class _WellnessSwitch extends StatelessWidget {
  const _WellnessSwitch({
    required this.on,
    required this.title,
    required this.hint,
    required this.onChanged,
  });

  final bool on;
  final String title;
  final String hint;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return MergeSemantics(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.cardTitleSm.copyWith(color: c.tx)),
                const SizedBox(height: 2),
                Text(hint, style: AppText.caption.copyWith(color: c.mu)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(
            key: const Key('focus_wellness_switch'),
            value: on,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
