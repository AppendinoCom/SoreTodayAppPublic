import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../program/program.dart';

/// A large answer to tap: an icon, a label and a line that explains it.
/// [isSelected] marks the answer already given.
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    required this.label,
    required this.onTap,
    this.icon,
    this.hint,
    this.isSelected = false,
    this.trailing,
    this.child,
    super.key,
  });

  final String label;
  final String? hint;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback? onTap;

  /// In place of the chevron or the tick.
  final Widget? trailing;

  /// More under the label, such as what to do next once chosen.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final hint = this.hint;
    final icon = this.icon;
    final child = this.child;
    return Semantics(
      button: true,
      selected: isSelected,
      child: SurfaceCard(
        onTap: onTap,
        color: isSelected ? c.acl : null,
        borderColor: isSelected ? c.ac : null,
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    IconTile(icon, size: 40, tint: isSelected ? c.card : null),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: AppText.cardTitle.copyWith(color: c.tx),
                        ),
                        if (hint != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            hint,
                            style: AppText.secondary.copyWith(color: c.mu),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  trailing ??
                      (isSelected
                          ? Icon(Icons.check_circle_rounded, color: c.ac)
                          : Icon(Icons.chevron_right_rounded, color: c.li)),
                ],
              ),
              ?child,
            ],
          ),
        ),
      ),
    );
  }
}

/// The title of a step and a line on why it is asked.
class StepHeading extends StatelessWidget {
  const StepHeading({
    required this.title,
    this.hint,
    this.centered = false,
    super.key,
  });

  final String title;
  final String? hint;

  /// Centres both lines, for the welcome step under its centred mark.
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final hint = this.hint;
    final align = centered ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: align,
            style: AppText.detailTitle.copyWith(color: c.tx),
          ),
        ),
        if (hint != null) ...[
          const SizedBox(height: 8),
          Text(
            hint,
            textAlign: align,
            style: AppText.bodyLg.copyWith(color: c.mu),
          ),
        ],
      ],
    );
  }
}

/// A step's answers under its heading, scrolling when the text is large.
class ChoiceList extends StatelessWidget {
  const ChoiceList({
    required this.title,
    required this.children,
    this.hint,
    this.footer,
    super.key,
  });

  final String title;
  final String? hint;
  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
    children: [
      StepHeading(title: title, hint: hint),
      const SizedBox(height: 22),
      for (final child in children) ...[child, const SizedBox(height: 10)],
      if (footer != null) ...[const SizedBox(height: 6), footer!],
    ],
  );
}
