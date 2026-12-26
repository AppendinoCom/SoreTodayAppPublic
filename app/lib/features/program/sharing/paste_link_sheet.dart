import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../domain/export/share_link.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../settings/account/account_sheets.dart';

/// Asks for a link someone sent and opens its plan.
Future<void> showPasteLink(BuildContext context) async {
  final link = await showModalBottomSheet<ShareLink>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _PasteLinkSheet(),
  );
  if (link == null || !context.mounted) return;
  await context.push(sharedPlanRoute(link.page.toString()));
}

class _PasteLinkSheet extends StatefulWidget {
  const _PasteLinkSheet();

  @override
  State<_PasteLinkSheet> createState() => _PasteLinkSheetState();
}

class _PasteLinkSheetState extends State<_PasteLinkSheet> {
  final _text = TextEditingController();
  bool _invalid = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text case final text?) {
      setState(() {
        _text.text = text.trim();
        _invalid = false;
      });
    }
  }

  void _open() {
    final link = parseShareLink(_text.text);
    if (link == null) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop(link);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AccountSheet(
      title: l10n.pasteLinkTitle,
      body: l10n.pasteLinkBody,
      children: [
        TextField(
          key: const ValueKey('paste_link_field'),
          controller: _text,
          autofocus: true,
          keyboardType: TextInputType.url,
          autocorrect: false,
          decoration: InputDecoration(
            hintText: l10n.pasteLinkHint,
            errorText: _invalid ? l10n.pasteLinkInvalid : null,
            suffixIcon: IconButton(
              tooltip: l10n.pasteLinkPaste,
              icon: const Icon(Icons.content_paste_rounded),
              onPressed: _paste,
            ),
          ),
          onChanged: (_) => setState(() => _invalid = false),
          onSubmitted: (_) => _open(),
        ),
        const SizedBox(height: 14),
        FilledButton(
          key: const ValueKey('paste_link_open'),
          onPressed: _text.text.trim().isEmpty ? null : _open,
          child: Text(l10n.pasteLinkOpen, style: AppText.button),
        ),
      ],
    );
  }
}
