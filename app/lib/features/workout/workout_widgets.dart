import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../common/sentence_case.dart';

/// Pills at the two ends of a line, each as wide as its words; where the
/// words of a language are too long for one line, under each other.
class PillLine extends StatelessWidget {
  const PillLine({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 8,
      runSpacing: 8,
      children: children,
    ),
  );
}

/// A small tappable pill with an icon and a label: the quick actions of an
/// exercise card.
class ActionPill extends StatelessWidget {
  const ActionPill({
    required this.label,
    required this.onTap,
    this.icon,
    this.color,
    this.isFilled = false,
    super.key,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;

  /// Tints the pill; neutral grey without one.
  final Color? color;

  /// A filled pill is the main thing to do next.
  final bool isFilled;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tint = color;
    final foreground = isFilled ? c.onAccent : tint ?? c.tx;
    final background = isFilled
        ? tint ?? c.ac
        : tint == null
        ? c.seg
        : tint.withValues(alpha: 0.12);
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 34,
          padding: EdgeInsets.only(left: icon == null ? 14 : 10, right: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: foreground),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.secondary.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A tiny label on an exercise's header: `ALT`, `SS 1/2`, `SKIPPED`.
class TagBadge extends StatelessWidget {
  const TagBadge(this.label, {required this.color, super.key});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    height: 18,
    padding: const EdgeInsets.symmetric(horizontal: 6),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(6),
    ),
    // As wide as its label: an alignment on the container itself would
    // stretch the badge over the whole row.
    child: Center(
      widthFactor: 1,
      child: Text(
        label.upperIn(context),
        style: AppText.tab.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    ),
  );
}

/// A round button with a symbol, for adding and removing sets.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: c.seg,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: 30,
            child: Icon(icon, size: 18, color: onTap == null ? c.li : c.tx),
          ),
        ),
      ),
    );
  }
}

/// A row of choices of which one is picked, drawn as a segmented control.
class Segments<T> extends StatelessWidget {
  const Segments({
    required this.options,
    required this.picked,
    required this.onPicked,
    super.key,
  });

  /// Every choice with its label, in the order shown.
  final Map<T, String> options;
  final T picked;
  final ValueChanged<T> onPicked;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.seg,
        borderRadius: BorderRadius.circular(AppRadii.option),
      ),
      child: Row(
        children: [
          for (final option in options.entries)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onPicked(option.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  height: 40,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: option.key == picked ? c.sega : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadii.field),
                    boxShadow: option.key == picked
                        ? context.shadows.card
                        : null,
                  ),
                  child: Text(
                    option.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.secondary.copyWith(
                      color: option.key == picked ? c.tx : c.mu,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The frame of a bottom sheet: a title, optionally a line under it, and
/// the content, kept clear of the keyboard and the home bar.
class SheetFrame extends StatelessWidget {
  const SheetFrame({
    required this.title,
    required this.child,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    // While the keyboard springs shut, iOS reports an inset below zero for
    // a few frames; a padding must never follow it there.
    final keyboard = math.max(0.0, MediaQuery.viewInsetsOf(context).bottom);
    return Padding(
      padding: EdgeInsets.only(left: 20, right: 20, bottom: keyboard + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.section.copyWith(color: c.tx)),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                subtitle!,
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            ),
          const SizedBox(height: 16),
          Flexible(child: child),
        ],
      ),
    );
  }
}

/// Opens a bottom sheet that grows with its content and the keyboard.
Future<T?> showAppSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: builder,
    );

/// Asks before something that cannot be taken back. `true` on a yes.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  required String cancelLabel,
}) async {
  final c = context.c;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title, style: AppText.section.copyWith(color: c.tx)),
      content: Text(body, style: AppText.bodySm.copyWith(color: c.mu)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel, style: TextStyle(color: c.mu)),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel, style: TextStyle(color: c.rd)),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
