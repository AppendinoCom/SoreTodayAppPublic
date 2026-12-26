import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';

/// Asks for one short value of a setting, such as the birth year, from
/// [initial]; [onSaved] gets the trimmed text unless the dialog was left.
Future<void> editSettingText(
  BuildContext context, {
  required String title,
  required String? initial,
  required void Function(String) onSaved,
  TextInputType keyboard = TextInputType.number,
}) async {
  final l10n = AppLocalizations.of(context);
  final field = TextEditingController(text: initial ?? '');
  final text = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        key: const Key('heart_zone_field'),
        controller: field,
        autofocus: true,
        keyboardType: keyboard,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          key: const Key('heart_zone_save'),
          onPressed: () => Navigator.of(context).pop(field.text.trim()),
          child: Text(l10n.actionSave),
        ),
      ],
    ),
  );
  field.dispose();
  if (text != null) onSaved(text);
}
