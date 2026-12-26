import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/glass/glass.dart';
import '../run_actions.dart';
import '../../common/notice/notice.dart';

/// A text field over a value of the draft. It reports what is typed and
/// takes the draft's value back when that changes behind it (an undo, a
/// row taken out above it).
class DraftField extends StatefulWidget {
  const DraftField({
    required this.value,
    required this.onChanged,
    this.label,
    this.hint,
    this.errorText,
    this.isNumber = false,
    this.maxLines = 1,
    this.autofocus = false,
    this.textAlign = TextAlign.start,
    this.capitalization = TextCapitalization.sentences,
    super.key,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String? label;
  final String? hint;
  final String? errorText;

  /// Digits only, with the number pad.
  final bool isNumber;
  final int maxLines;
  final bool autofocus;
  final TextAlign textAlign;
  final TextCapitalization capitalization;

  @override
  State<DraftField> createState() => _DraftFieldState();
}

class _DraftFieldState extends State<DraftField> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(DraftField old) {
    super.didUpdateWidget(old);
    // What is typed and what the draft made of it differ by spaces at most.
    if (widget.value.trim() != _controller.text.trim()) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      minLines: 1,
      maxLines: widget.maxLines,
      textAlign: widget.textAlign,
      textCapitalization: widget.capitalization,
      keyboardType: widget.isNumber
          ? TextInputType.number
          : (widget.maxLines > 1 ? TextInputType.multiline : null),
      inputFormatters: [
        if (widget.isNumber) FilteringTextInputFormatter.digitsOnly,
      ],
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        hintText: widget.hint,
        errorText: widget.errorText,
        isDense: true,
      ),
    );
    final label = widget.label;
    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [FieldLabel(label), field],
    );
  }
}

/// The small label above a field of a form.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 2, bottom: 6),
    child: Text(
      text,
      style: AppText.caption.copyWith(
        color: context.c.mu,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// The number of a set in the editor: `1`, `W2`.
class SetNumber extends StatelessWidget {
  const SetNumber(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.seg, shape: BoxShape.circle),
      child: Text(label, style: AppText.counter.copyWith(color: c.mu)),
    );
  }
}

/// A count with a button to either side.
class CountStepper extends StatelessWidget {
  const CountStepper({
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 99,
    this.semanticLabel,
    super.key,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    Widget button(IconData icon, int next, String tooltip) => IconButton(
      tooltip: tooltip,
      onPressed: next < min || next > max ? null : () => onChanged(next),
      icon: Icon(icon, size: 20),
      color: c.tx,
      disabledColor: c.li,
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
    );
    return Semantics(
      label: semanticLabel,
      value: '$value',
      child: Container(
        decoration: BoxDecoration(
          color: c.seg,
          borderRadius: BorderRadius.circular(AppRadii.field),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            button(Icons.remove_rounded, value - 1, l10n.editFewer),
            SizedBox(
              width: 28,
              child: Text(
                '$value',
                textAlign: TextAlign.center,
                style: AppText.counter.copyWith(color: c.tx, fontSize: 16),
              ),
            ),
            button(Icons.add_rounded, value + 1, l10n.editMore),
          ],
        ),
      ),
    );
  }
}

/// The bar at the bottom of an editor screen, above the home indicator.
class EditorBar extends StatelessWidget {
  const EditorBar({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.bd)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              for (final (index, child) in children.indexed) ...[
                if (index > 0) const SizedBox(width: 12),
                Expanded(
                  flex: index == children.length - 1 ? 2 : 1,
                  child: child,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The inside of a bottom sheet with a form: a title, what scrolls, and
/// buttons that stay above the keyboard. With [pinned] (a week pager, a
/// range) that bar stays at the top of the sheet while [below] scrolls
/// under it; [children] come before it.
class SheetForm extends StatelessWidget {
  const SheetForm({
    required this.title,
    required this.children,
    this.subtitle,
    this.footer,
    this.pinned,
    this.pinnedKey,
    this.below = const [],
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final Widget? footer;
  final Widget? pinned;

  /// What [below] shows; when it changes, [below] starts over under the bar.
  final Object? pinnedKey;
  final List<Widget> below;

  static const _sides = 20.0;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final head = [
      Text(
        title,
        style: AppText.detailTitle.copyWith(color: c.tx, fontSize: 22),
      ),
      if (subtitle != null)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle!, style: AppText.bodySm.copyWith(color: c.mu)),
        ),
      const SizedBox(height: 16),
      ...children,
    ];
    final bar = pinned;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: bar == null
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(_sides, 0, _sides, 12),
                      child: _column(head),
                    )
                  : CustomScrollView(
                      shrinkWrap: true,
                      slivers: [
                        _padded(head, bottom: 0),
                        PinnedFilterBar(
                          resetKey: pinnedKey,
                          top: 0,
                          padding: const EdgeInsets.fromLTRB(
                            _sides,
                            4,
                            _sides,
                            4,
                          ),
                          child: bar,
                        ),
                        _padded(below, bottom: 12),
                      ],
                    ),
            ),
            if (footer != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(_sides, 4, _sides, 12),
                child: footer,
              ),
          ],
        ),
      ),
    );
  }

  static Widget _column(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: children,
  );

  static Widget _padded(List<Widget> children, {required double bottom}) =>
      SliverPadding(
        padding: EdgeInsets.fromLTRB(_sides, 0, _sides, bottom),
        sliver: SliverToBoxAdapter(child: _column(children)),
      );
}

/// Opens a bottom sheet over everything, tall enough for a form.
Future<T?> showEditorSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.92,
      ),
      useSafeArea: true,
      builder: builder,
    );

/// Asks for one line of text, a name mostly. Gives back what was typed,
/// trimmed; `null` when the sheet was left or nothing was typed.
Future<String?> showNameSheet(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  String initial = '',
  String? hint,
}) => showEditorSheet<String>(
  context,
  (context) => _NameSheet(
    title: title,
    confirmLabel: confirmLabel,
    initial: initial,
    hint: hint,
  ),
);

class _NameSheet extends StatefulWidget {
  const _NameSheet({
    required this.title,
    required this.confirmLabel,
    required this.initial,
    this.hint,
  });

  final String title;
  final String confirmLabel;
  final String initial;
  final String? hint;

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  late String _text = widget.initial;

  void _confirm() {
    final text = _text.trim();
    if (text.isNotEmpty) Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) => SheetForm(
    title: widget.title,
    footer: FilledButton(
      onPressed: _text.trim().isEmpty ? null : _confirm,
      child: Text(widget.confirmLabel),
    ),
    children: [
      DraftField(
        value: _text,
        hint: widget.hint,
        autofocus: true,
        onChanged: (text) => setState(() => _text = text),
      ),
    ],
  );
}

/// Asks before unsaved changes are thrown away.
Future<bool> confirmDiscard(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return confirmAction(
    context,
    title: l10n.editDiscardTitle,
    body: l10n.editDiscardBody,
    confirmLabel: l10n.editDiscard,
    isDestructive: true,
  );
}

/// A short notice of an editor: [kind] by default a step that went
/// through, or with [onUndo] a removal that can be taken back.
void showEditorMessage(
  BuildContext context,
  String message, {
  VoidCallback? onUndo,
  NoticeKind kind = NoticeKind.success,
}) {
  final notices = Notices.of(context);
  if (onUndo != null) return notices.undo(message, onUndo: onUndo);
  notices.show(message, kind: kind);
}

/// Closes an editor screen. Its notice goes with it: an undo of a draft
/// that is closing would take back nothing.
void closeEditor(BuildContext context) {
  Notices.of(context).dismiss();
  Navigator.of(context).pop();
}
