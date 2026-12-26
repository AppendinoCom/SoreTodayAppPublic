import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';

/// The heading over a group of choices.
class TakenHeading extends StatelessWidget {
  const TakenHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 0, 2, 8),
    child: Text(
      text,
      style: AppText.caption.copyWith(
        fontWeight: FontWeight.w600,
        color: context.c.mu,
      ),
    ),
  );
}

/// One way to go on, done at a tap.
class TakenChoice extends StatelessWidget {
  const TakenChoice({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
    super.key,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        child: Material(
          color: c.inputBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.option),
            side: BorderSide(color: c.bd),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  leading,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppText.cardTitleSm.copyWith(color: c.tx),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: AppText.caption.copyWith(color: c.mu),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right_rounded, size: 22, color: c.li),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Beside "do the next one first", as wide as the pictures of the
/// exercises under it.
class LaterTile extends StatelessWidget {
  const LaterTile({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      width: 72,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.acl,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(Icons.swap_vert_rounded, size: 24, color: c.ac),
    );
  }
}
