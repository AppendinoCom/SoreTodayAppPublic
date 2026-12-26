import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../sentence_case.dart';

/// How much of a group of options is ticked.
enum GroupTick { none, some, all }

/// The title over a group of options in a list to pick from. Given
/// [onTap], it ticks the whole group and shows how much of it is ticked.
class ChoiceGroupHeading extends StatelessWidget {
  const ChoiceGroupHeading({
    required this.title,
    this.tick = GroupTick.none,
    this.onTap,
    super.key,
  });

  final String title;
  final GroupTick tick;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final text = Text(
      title.upperIn(context),
      style: AppText.eyebrow.copyWith(color: c.mu),
    );
    final onTap = this.onTap;
    if (onTap == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
        child: text,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Semantics(
        button: true,
        selected: tick == GroupTick.all,
        child: InkWell(
          key: Key('choice_group_$title'),
          borderRadius: BorderRadius.circular(AppRadii.field),
          onTap: onTap,
          child: Padding(
            // As tall as a thumb needs, the tick where the rows have theirs.
            padding: const EdgeInsets.fromLTRB(4, 12, 17, 6),
            child: Row(
              children: [
                Expanded(child: text),
                SizedBox(
                  width: 22,
                  child: Icon(
                    switch (tick) {
                      GroupTick.all => Icons.check_circle_rounded,
                      GroupTick.some => Icons.remove_circle_outline_rounded,
                      GroupTick.none => Icons.circle_outlined,
                    },
                    size: 20,
                    color: tick == GroupTick.none ? c.li : c.ac,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
