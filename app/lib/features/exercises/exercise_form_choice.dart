import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';

/// A field of the exercise form that opens something to choose from: what
/// is chosen, or an invitation to choose.
class ExerciseFormChoice extends StatelessWidget {
  const ExerciseFormChoice({
    required this.onTap,
    this.value,
    this.hint,
    this.icon = Icons.expand_more_rounded,
    super.key,
  });

  /// `null` and empty when nothing is chosen.
  final String? value;

  /// The invitation, in place of the plain one.
  final String? hint;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final chosen = value ?? '';
    final radius = BorderRadius.circular(AppRadii.option);
    return Semantics(
      button: true,
      child: Material(
        color: c.inputBg,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: c.bd),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 10, 13),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    chosen.isEmpty
                        ? hint ?? AppLocalizations.of(context).libChoose
                        : chosen,
                    style: AppText.bodyLg.copyWith(
                      color: chosen.isEmpty ? c.li : c.tx,
                    ),
                  ),
                ),
                Icon(icon, color: c.mu, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
