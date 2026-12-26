import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';

/// Where the text of a row starts: padding, icon badge, gap.
const _textInset = 16.0 + IconBadge.size + 14.0;

/// A quiet label above a card of rows, with room below for the next group.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({
    required this.label,
    required this.children,
    this.hint,
    super.key,
  });

  final String label;

  /// What the lifter has to know about the whole group, under its name.
  final String? hint;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(4, 0, 4, hint == null ? 10 : 4),
          child: Text(
            label,
            style: AppText.secondary.copyWith(
              fontWeight: FontWeight.w500,
              color: context.c.mu,
            ),
          ),
        ),
        if (hint case final hint?)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
            child: Text(
              hint,
              style: AppText.caption.copyWith(color: context.c.mu),
            ),
          ),
        SettingsCard(children: children),
      ],
    ),
  );
}

/// A card of rows parted by hairlines that start where the text does.
class SettingsCard extends StatelessWidget {
  const SettingsCard({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: c.bd),
        boxShadow: context.shadows.card,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(AppRadii.card),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, child) in children.indexed) ...[
              if (index > 0)
                Divider(height: 1, indent: _textInset, color: c.divider),
              child,
            ],
          ],
        ),
      ),
    );
  }
}

/// A rounded square with an icon, tinted in the colour of its setting.
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {this.color, this.tint, super.key});

  static const size = 36.0;

  final IconData icon;
  final Color? color;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tint ?? c.seg,
        borderRadius: BorderRadius.circular(11),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 19, color: color ?? c.mu),
    );
  }
}

/// Greys out a setting that has no effect right now and keeps taps away.
class Dimmed extends StatelessWidget {
  const Dimmed({required this.when, required this.child, super.key});

  final bool when;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: when,
    child: AnimatedOpacity(
      opacity: when ? 0.4 : 1,
      duration: const Duration(milliseconds: 160),
      child: child,
    ),
  );
}

/// A row of a settings card: badge, title with an optional line under it,
/// and something at the end (a chevron when the row opens something).
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    required this.icon,
    required this.title,
    this.color,
    this.tint,
    this.subtitle,
    this.value,
    this.trailing,
    this.onTap,
    this.titleColor,
    super.key,
  });

  final IconData icon;
  final Color? color;
  final Color? tint;
  final String title;
  final String? subtitle;

  /// A short current value shown before the chevron.
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final end =
        trailing ??
        (onTap == null
            ? null
            : Icon(Icons.chevron_right_rounded, size: 22, color: c.li));
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            IconBadge(icon, color: color, tint: tint),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.cardTitleSm.copyWith(
                      color: titleColor ?? c.tx,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                  ],
                ],
              ),
            ),
            if (value != null) ...[
              const SizedBox(width: 12),
              Text(value!, style: AppText.bodySm.copyWith(color: c.mu)),
            ],
            if (end != null) ...[const SizedBox(width: 8), end],
          ],
        ),
      ),
    );
  }
}

/// A row that turns something on or off; the whole row is the switch.
class SwitchTile extends StatelessWidget {
  const SwitchTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.color,
    this.tint,
    this.subtitle,
    super.key,
  });

  final IconData icon;
  final Color? color;
  final Color? tint;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  // One node, enabled, with the row's tap: a lone `toggled` around the row
  // read on iOS as a dimmed ("disabled") switch (2026-12-21).
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      toggled: value,
      enabled: true,
      child: SettingsTile(
        icon: icon,
        color: color,
        tint: tint,
        title: title,
        subtitle: subtitle,
        onTap: () {
          HapticFeedback.selectionClick();
          onChanged(!value);
        },
        trailing: _Switch(on: value),
      ),
    ),
  );
}

/// The look of a switch; its row takes the taps.
class _Switch extends StatelessWidget {
  const _Switch({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: 50,
      height: 30,
      padding: const EdgeInsets.all(3),
      alignment: on ? Alignment.centerRight : Alignment.centerLeft,
      decoration: BoxDecoration(
        color: on ? c.ac : c.seg,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: on ? Colors.transparent : c.bds),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(color: c.onScrim, shape: BoxShape.circle),
        child: const SizedBox.square(dimension: 22),
      ),
    );
  }
}

/// A small tag such as "Soon".
class SettingsPill extends StatelessWidget {
  const SettingsPill(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.seg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        text,
        style: AppText.caption.copyWith(
          fontWeight: FontWeight.w600,
          color: c.mu,
        ),
      ),
    );
  }
}
