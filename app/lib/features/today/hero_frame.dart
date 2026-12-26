import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../program/program.dart';

/// From this text scale on, the hero drops its preview and shortens its
/// words (the mockup `today-A-10`).
const compactTextScale = 2.0;

/// Whether the hero uses its compact layout: at a text scale of
/// [compactTextScale] or more.
bool isCompactHero(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) >= 10 * compactTextScale;

/// The one card at the top of Today, named after its state for tests.
class HeroFrame extends StatelessWidget {
  const HeroFrame({required this.name, required this.child, super.key});

  final String name;
  final Widget child;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    key: ValueKey('today_hero_$name'),
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
    child: child,
  );
}

/// The one filled button of the hero, full width, with a play mark when
/// it starts something.
class HeroPrimaryButton extends StatelessWidget {
  const HeroPrimaryButton({
    required this.label,
    required this.onPressed,
    this.plays = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool plays;

  @override
  Widget build(BuildContext context) {
    final text = Text(label, maxLines: 2, textAlign: TextAlign.center);
    return plays && !isCompactHero(context)
        ? FilledButton.icon(
            onPressed: onPressed,
            icon: const Icon(Icons.play_arrow_rounded),
            label: text,
          )
        : FilledButton(onPressed: onPressed, child: text);
  }
}

/// A quiet link under the hero or inside it: "Do something else".
class QuietLink extends StatelessWidget {
  const QuietLink({
    required this.label,
    required this.onPressed,
    this.isMuted = false,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  /// Grey instead of the accent: "End workout".
  final bool isMuted;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Center(
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(foregroundColor: isMuted ? c.mu : c.acd),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

/// The eyebrow and the title of a hero, with an optional icon tile
/// leading them.
class HeroHeading extends StatelessWidget {
  const HeroHeading({
    required this.eyebrow,
    required this.title,
    this.eyebrowColor,
    this.tile,
    this.trailing,
    super.key,
  });

  final String eyebrow;
  final String title;
  final Color? eyebrowColor;
  final Widget? tile;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Eyebrow(eyebrow, color: eyebrowColor ?? c.acd)),
            ?trailing,
          ],
        ),
        const SizedBox(height: 6),
        Text(title, style: AppText.detailTitle.copyWith(color: c.tx)),
      ],
    );
    final tile = this.tile;
    if (tile == null || isCompactHero(context)) return texts;
    return Row(
      children: [
        tile,
        const SizedBox(width: 14),
        Expanded(child: texts),
      ],
    );
  }
}

/// A row that says what comes next, inside the hero after a divider:
/// "Up next · Saturday", "Day 3: Lower".
class UpNextRow extends StatelessWidget {
  const UpNextRow({
    required this.when,
    required this.what,
    this.onTap,
    super.key,
  });

  final String when;
  final String what;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 28, color: c.divider),
        InkWell(
          key: const ValueKey('today_up_next'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.option),
          child: Row(
            children: [
              if (!isCompactHero(context)) ...[
                IconTile(
                  Icons.calendar_today_rounded,
                  color: c.mu,
                  tint: c.seg,
                  size: 36,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      when,
                      key: const ValueKey('today_up_next_when'),
                      style: AppText.secondary.copyWith(color: c.mu),
                    ),
                    Text(what, style: AppText.cardTitle.copyWith(color: c.tx)),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(Icons.chevron_right_rounded, color: c.li, size: 20),
            ],
          ),
        ),
      ],
    );
  }
}
