import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/choices/choice_group.dart';
import '../common/choices/stepper_row.dart';
import '../common/choices/value_row.dart';
import 'generate_controller.dart';
import 'smart_focus_sheet.dart';
import 'smart_labels.dart';

/// What the session is made for: the gym, the time, what to train today
/// and the profile it follows.
class SmartOptions extends ConsumerWidget {
  const SmartOptions({
    required this.state,
    required this.onGym,
    required this.onChoice,
    super.key,
  });

  final GenerateState state;
  final VoidCallback onGym;
  final VoidCallback onChoice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final controller = ref.read(generateProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoiceGroup(
          children: [
            ValueRow(
              key: const Key('gen_gym'),
              label: l10n.genGym,
              value: state.gym?.name ?? l10n.gymNone,
              leading: Icon(Icons.location_on_outlined, size: 20, color: c.acd),
              onTap: onGym,
            ),
            StepperRow<int>(
              key: const Key('gen_minutes'),
              label: l10n.genMinutes,
              values: generateMinutes,
              value: state.minutes,
              labelOf: l10n.minutesShort,
              onChanged: controller.setMinutes,
            ),
            ValueRow(
              key: const Key('gen_choice'),
              label: l10n.smartChoice,
              value: sessionChoiceLabel(l10n, state.choice),
              onTap: onChoice,
            ),
          ],
        ),
        const SizedBox(height: 4),
        _ProfileLine(state: state),
      ],
    );
  }
}

/// The goal the session follows; a tap opens the profile.
class _ProfileLine extends StatelessWidget {
  const _ProfileLine({required this.state});

  final GenerateState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return InkWell(
      key: const Key('gen_profile_line'),
      onTap: () => context.push(trainingProfileRoute),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(Icons.flag_outlined, size: 18, color: c.acd),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                state.hasProfile
                    ? l10n.smartGoal(goalLabel(l10n, state.profile.goal))
                    : l10n.smartProfileHint,
                style: AppText.secondary.copyWith(color: c.tx),
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: c.li),
          ],
        ),
      ),
    );
  }
}
