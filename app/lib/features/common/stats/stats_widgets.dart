import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../sentence_case.dart';
import '../shrink_text.dart';

/// The card every block of history and statistics sits on.
class StatsCard extends StatelessWidget {
  const StatsCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final radius = BorderRadius.circular(AppRadii.card);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: context.shadows.card,
      ),
      child: Material(
        color: color ?? c.card,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: c.bd),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// A number with what it counts: `THIS WEEK` / `3` / `workouts`.
class StatTile extends StatelessWidget {
  const StatTile({
    required this.label,
    required this.value,
    this.detail,
    this.icon,
    this.tint,
    this.onTap,
    super.key,
  });

  final String label;
  final String value;
  final String? detail;
  final IconData? icon;

  /// Colour of the icon; the accent when left out.
  final Color? tint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return StatsCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: tint ?? c.ac),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  label.upperIn(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.eyebrow.copyWith(color: c.mu),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: AppText.detailTitle.copyWith(
                color: c.tx,
                fontSize: 22,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (detail != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                detail!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption.copyWith(color: c.mu),
              ),
            ),
        ],
      ),
    );
  }
}

/// A section's heading with an optional action on the right.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {this.detail, this.trailing, super.key});

  final String title;
  final String? detail;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                text: title,
                children: [
                  if (detail != null)
                    TextSpan(
                      text: '  $detail',
                      style: AppText.secondary.copyWith(color: c.mu),
                    ),
                ],
              ),
              style: AppText.section.copyWith(color: c.tx),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A small tinted label: a muscle group, a record, a state.
class InfoPill extends StatelessWidget {
  const InfoPill(this.label, {this.color, this.tint, this.icon, super.key});

  final String label;

  /// Text colour; muted on a neutral fill when left out.
  final Color? color;
  final Color? tint;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final foreground = color ?? c.mu;
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: tint ?? (color == null ? c.seg : color!.withValues(alpha: 0.14)),
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A filter that is on or off: accent fill when on.
class FilterPill extends StatelessWidget {
  const FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
    super.key,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final foreground = isSelected ? c.onAccent : c.mu;
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? c.ac : c.card,
        shape: StadiumBorder(
          side: BorderSide(color: isSelected ? c.ac : c.bds),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            // As wide as its label, also where the parent offers more.
            child: Center(
              widthFactor: 1,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 15, color: foreground),
                    const SizedBox(width: 5),
                  ],
                  Text(
                    label,
                    style: AppText.secondary.copyWith(
                      fontWeight: FontWeight.w600,
                      color: foreground,
                    ),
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

/// A segmented control: a grey track with the picked segment raised.
class SegmentedPicker<T> extends StatelessWidget {
  const SegmentedPicker({
    required this.values,
    required this.selected,
    required this.onChanged,
    required this.labelOf,
    this.height = 34,
    this.keyOf,
    super.key,
  });

  final List<T> values;
  final T selected;
  final ValueChanged<T> onChanged;
  final String Function(T value) labelOf;

  /// The least height of a segment; it grows with large text.
  final double height;

  /// A key for each segment, for tests.
  final Key Function(T value)? keyOf;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.seg,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Row(
        children: [
          for (final value in values) Expanded(child: _segment(context, value)),
        ],
      ),
    );
  }

  Widget _segment(BuildContext context, T value) {
    final c = context.c;
    final isOn = value == selected;
    return Semantics(
      key: keyOf?.call(value),
      button: true,
      selected: isOn,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          constraints: BoxConstraints(minHeight: height),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: isOn ? c.sega : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadii.field - 3),
            boxShadow: isOn ? context.shadows.card : null,
          ),
          child: ShrinkText(
            labelOf(value),
            alignment: Alignment.center,
            style: AppText.secondary.copyWith(
              fontWeight: isOn ? FontWeight.w600 : FontWeight.w500,
              color: isOn ? c.tx : c.mu,
            ),
          ),
        ),
      ),
    );
  }
}

/// What a list shows while it has nothing: an icon, a line, a hint.
class EmptyHint extends StatelessWidget {
  const EmptyHint({
    required this.icon,
    required this.title,
    this.body,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: c.acl, shape: BoxShape.circle),
            child: Icon(icon, color: c.acd, size: 26),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppText.cardTitle.copyWith(color: c.tx),
          ),
          if (body != null) ...[
            const SizedBox(height: 6),
            Text(
              body!,
              textAlign: TextAlign.center,
              style: AppText.bodySm.copyWith(color: c.mu),
            ),
          ],
        ],
      ),
    );
  }
}
