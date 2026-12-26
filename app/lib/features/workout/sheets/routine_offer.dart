import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../workout_controller.dart';
import '../workout_widgets.dart';

/// What a finished free workout offers for the lifter's routines: to be
/// kept as a new one, or to bring the one it started from up to what was
/// trained. Once done it says so and cannot be pressed again.
class RoutineOfferButton extends ConsumerStatefulWidget {
  const RoutineOfferButton({
    required this.workoutId,
    required this.offer,
    this.name,
    super.key,
  });

  final String workoutId;
  final RoutineOffer offer;

  /// What the workout goes by, as a first guess for the routine's name.
  final String? name;

  @override
  ConsumerState<RoutineOfferButton> createState() => _RoutineOfferState();
}

class _RoutineOfferState extends ConsumerState<RoutineOfferButton> {
  var _isDone = false;

  WorkoutController get _controller =>
      ref.read(workoutProvider(widget.workoutId).notifier);

  Future<void> _run() async {
    if (widget.offer == RoutineOffer.update) {
      await _controller.updateRoutine();
    } else {
      final name = await showAppSheet<String>(
        context,
        (context) => _NameSheet(initial: widget.name ?? ''),
      );
      if (name == null || !mounted) return;
      await _controller.saveAsRoutine(name);
    }
    if (mounted) setState(() => _isDone = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final isUpdate = widget.offer == RoutineOffer.update;
    if (_isDone) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_rounded, size: 18, color: c.gr),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                isUpdate ? l10n.rtRoutineUpdated : l10n.rtRoutineSaved,
                style: AppText.bodySm.copyWith(color: c.tx),
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isUpdate)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.rtUpdateRoutineBody,
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(color: c.mu),
            ),
          ),
        OutlinedButton.icon(
          onPressed: _run,
          icon: Icon(
            isUpdate ? Icons.sync_rounded : Icons.bookmark_add_outlined,
            size: 20,
          ),
          label: Text(isUpdate ? l10n.rtUpdateRoutine : l10n.rtSaveAsRoutine),
        ),
      ],
    );
  }
}

/// Asks what the new routine is called.
class _NameSheet extends StatefulWidget {
  const _NameSheet({required this.initial});

  final String initial;

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _confirm() {
    final name = _text.text.trim();
    if (name.isNotEmpty) Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SheetFrame(
      title: l10n.rtSaveAsRoutine,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _text,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _confirm(),
            decoration: InputDecoration(
              labelText: l10n.rtRoutineName,
              hintText: l10n.rtRoutineNameHint,
            ),
          ),
          const SizedBox(height: 16),
          ListenableBuilder(
            listenable: _text,
            builder: (context, child) => FilledButton(
              onPressed: _text.text.trim().isEmpty ? null : _confirm,
              child: Text(l10n.sheetSave),
            ),
          ),
        ],
      ),
    );
  }
}
