import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/choice_scales_provider.dart';
import '../../../domain/bands/band_scale.dart';
import '../../../domain/choices/choice_presets.dart';
import '../../../domain/model/choice_scale.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../sentence_case.dart';
import 'choice_look.dart';
import '../notice/notice.dart';

/// The buttons under a list being edited: start from a saved list (or a
/// built-in one), and keep this one to use in other plans.
class ChoicePresetActions extends ConsumerWidget {
  const ChoicePresetActions({
    required this.scale,
    required this.onPicked,
    super.key,
  });

  final ChoiceScale scale;

  /// A list was picked; it is a copy, so editing it changes no saved list.
  final ValueChanged<ChoiceScale> onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      children: [
        TextButton.icon(
          icon: const Icon(Icons.playlist_add_rounded),
          label: Text(l10n.choiceUseSaved),
          onPressed: () async {
            final picked = await showSavedScalesSheet(context);
            if (picked != null) onPicked(picked);
          },
        ),
        TextButton.icon(
          icon: const Icon(Icons.bookmark_add_outlined),
          label: Text(l10n.choiceSave),
          onPressed: scale.isEmpty ? null : () => _save(context, ref),
        ),
      ],
    );
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    final name = await showDialog<String>(
      context: context,
      useRootNavigator: true,
      builder: (context) => _NameDialog(title: l10n.choiceSaveTitle),
    );
    if (name == null) return;
    await ref.read(savedScalesProvider.notifier).save(scale, name);
    notices.show(l10n.choiceSaved(name));
  }
}

/// Lets the lifter pick a list to start from: the built-in band lists and
/// their own saved ones, which they can also delete here.
Future<ChoiceScale?> showSavedScalesSheet(BuildContext context) =>
    showModalBottomSheet<ChoiceScale>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const _SavedScalesSheet(),
    );

class _SavedScalesSheet extends ConsumerWidget {
  const _SavedScalesSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final saved = ref.watch(savedScalesProvider).value ?? const [];
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Text(
        text.upperIn(context),
        style: AppText.eyebrow.copyWith(color: c.li),
      ),
    );
    Widget tile(String name, ChoiceScale scale, {Widget? trailing}) => ListTile(
      title: Text(name),
      subtitle: _Preview(scale: scale),
      trailing: trailing,
      onTap: () => Navigator.of(context).pop(scale),
    );
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          heading(l10n.choiceGymBands),
          tile(l10n.choiceGymBandsAssist, gymBandScale(BandRole.assistance)),
          tile(l10n.choiceGymBandsResist, gymBandScale(BandRole.resistance)),
          heading(l10n.choiceBuiltIn),
          tile(
            l10n.choiceAssistanceBands,
            builtInScale(BuiltInScale.assistanceBands),
          ),
          tile(
            l10n.choiceResistanceBands,
            builtInScale(BuiltInScale.resistanceBands),
          ),
          if (saved.isNotEmpty) heading(l10n.choiceYourLists),
          for (final scale in saved)
            tile(
              scale.name!,
              scale,
              trailing: IconButton(
                tooltip: l10n.choiceDeleteSaved(scale.name!),
                icon: Icon(Icons.delete_outline_rounded, color: c.mu),
                onPressed: () =>
                    ref.read(savedScalesProvider.notifier).delete(scale.name!),
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// The values of a list in a line of swatches, and which way it runs.
class _Preview extends StatelessWidget {
  const _Preview({required this.scale});

  final ChoiceScale scale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final direction = scale.direction == ScaleDirection.harder
        ? l10n.choiceHarderDown
        : l10n.choiceEasierDown;
    return Text.rich(
      TextSpan(
        children: [
          for (final value in scale.values)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsets.only(right: 3),
                child: ChoiceSwatch(color: value.color, size: 10),
              ),
            ),
          TextSpan(
            text: ' ${l10n.choiceListSummary(scale.values.length, direction)}',
          ),
        ],
      ),
      style: AppText.caption.copyWith(color: context.c.mu),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.title});

  final String title;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _confirm() {
    final name = _name.text.trim();
    if (name.isNotEmpty) Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.choiceSaveBody),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('choice.saveName'),
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l10n.choiceSaveName),
            onSubmitted: (_) => _confirm(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(onPressed: _confirm, child: Text(l10n.actionSave)),
      ],
    );
  }
}
