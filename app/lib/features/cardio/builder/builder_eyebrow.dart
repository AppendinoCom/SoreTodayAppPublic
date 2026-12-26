import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../common/sentence_case.dart';

/// A small upper-case heading over a part of the builder.
class BuilderEyebrow extends StatelessWidget {
  const BuilderEyebrow(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 6),
    child: Text(
      text.upperIn(context),
      style: AppText.eyebrow.copyWith(color: context.c.mu),
    ),
  );
}
