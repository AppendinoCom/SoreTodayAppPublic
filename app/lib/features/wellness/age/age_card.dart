import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import 'age_actions.dart';
import '../../../app/theme.dart';
import '../../../domain/wellness/biological_age.dart';
import '../../../domain/wellness/biological_age_rules.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/stats/stats_widgets.dart';
import 'age_scale.dart';
import 'age_text.dart';

/// The Biological age card, last on the Wellness tab (docs/WELLNESS.md
/// part 9, board A1): the estimate, its gap to calendar age and the scale.
/// With too little data it says how far along it is; without a birth year
/// it asks for one and leads to where it is set. A tap opens the page.
class BiologicalAgeCard extends StatelessWidget {
  const BiologicalAgeCard({required this.age, super.key});

  final BiologicalAge age;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final estimate = age.estimate;
    return StatsCard(
      key: const Key('wellness_biological_age'),
      onTap: () => context.push(biologicalAgeRoute),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  l10n.baTitle,
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
              ),
              const SizedBox(width: 8),
              InfoPill(l10n.baEstimate),
              const Spacer(),
              Icon(Icons.chevron_right_rounded, color: c.li),
            ],
          ),
          const SizedBox(height: 8),
          ...switch ((estimate, age.missing)) {
            (final value?, _) => _estimate(l10n, c, value),
            (_, AgeMissing.birthYear) => _birthYear(context, l10n, c),
            _ => [
              Text(
                l10n.baTooLittle(
                  age.habits.sleepNights,
                  AgeRules.minimumSleepNights,
                ),
                key: const Key('biological_age_too_little'),
                style: AppText.bodySm.copyWith(color: c.mu),
              ),
            ],
          },
        ],
      ),
    );
  }

  List<Widget> _estimate(AppLocalizations l10n, AppPalette c, double value) => [
    Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          yearsText(l10n, value),
          key: const Key('biological_age_value'),
          style: AppText.screenTitle.copyWith(color: c.tx, fontSize: 40),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            gapText(l10n, age),
            style: AppText.secondary.copyWith(color: c.mu),
          ),
        ),
      ],
    ),
    AgeScale(age: age.age!, estimate: value),
    const SizedBox(height: 6),
    Text(l10n.baCardFoot, style: AppText.secondary.copyWith(color: c.mu)),
  ];

  List<Widget> _birthYear(
    BuildContext context,
    AppLocalizations l10n,
    AppPalette c,
  ) => [
    Text(
      needsBirthYearText(context),
      key: const Key('biological_age_birth_year'),
      style: AppText.bodySm.copyWith(color: c.mu),
    ),
    const SizedBox(height: 10),
    OutlinedButton(
      key: const Key('biological_age_add_birth_year'),
      onPressed: () => openBirthYear(context),
      child: Text(l10n.baAddBirthYear),
    ),
  ];
}
