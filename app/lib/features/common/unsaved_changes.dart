import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import 'choices/action_sheet.dart';

/// What the lifter answers when leaving an editor with changes not saved.
enum UnsavedChoice { save, discard, keepEditing }

/// Asks what to do with changes not saved: save them, throw them away or
/// stay. Closing the sheet without an answer is staying.
Future<UnsavedChoice> askUnsavedChanges(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final choice = await showActionSheet<UnsavedChoice>(
    context,
    title: l10n.unsavedTitle,
    actions: [
      SheetAction(
        value: UnsavedChoice.save,
        label: l10n.actionSave,
        icon: Icons.check_rounded,
      ),
      SheetAction(
        value: UnsavedChoice.discard,
        label: l10n.editDiscard,
        icon: Icons.delete_outline_rounded,
        isDestructive: true,
      ),
      SheetAction(
        value: UnsavedChoice.keepEditing,
        label: l10n.unsavedKeepEditing,
        icon: Icons.edit_outlined,
      ),
    ],
  );
  return choice ?? UnsavedChoice.keepEditing;
}

/// Keeps an editor page from being left with changes not saved: the back
/// button, the back swipe and Android's back ask [askUnsavedChanges]
/// first. With nothing changed ([isDirty] false) the page leaves as any
/// other, so the iOS back swipe follows the finger.
///
/// [onSave] saves and closes the page itself (it may stay when what was
/// typed cannot be saved); discarding pops the page.
///
/// A bottom sheet dragged down closes without asking: Flutter pops it
/// directly. [onSwipedAway] then keeps what was changed, so a swipe
/// never throws a choice away unseen; without it the changes go.
class UnsavedChangesGuard extends StatefulWidget {
  const UnsavedChangesGuard({
    required this.isDirty,
    required this.onSave,
    required this.child,
    this.onSwipedAway,
    super.key,
  });

  final bool isDirty;
  final Future<void> Function() onSave;
  final Future<void> Function()? onSwipedAway;
  final Widget child;

  @override
  State<UnsavedChangesGuard> createState() => _GuardState();
}

class _GuardState extends State<UnsavedChangesGuard> {
  /// The lifter answered: saved or thrown away on purpose.
  var _answered = false;

  Future<void> _ask(BuildContext context) async {
    final choice = await askUnsavedChanges(context);
    if (!context.mounted) return;
    switch (choice) {
      case UnsavedChoice.save:
        _answered = true;
        await widget.onSave();
      case UnsavedChoice.discard:
        _answered = true;
        Navigator.of(context).pop();
      case UnsavedChoice.keepEditing:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !widget.isDirty,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) {
        _ask(context);
      } else if (widget.isDirty && !_answered) {
        widget.onSwipedAway?.call();
      }
    },
    child: widget.child,
  );
}
