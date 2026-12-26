import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/media/youtube.dart';
import '../../domain/model/exercise.dart';
import '../../l10n/generated/app_localizations.dart';

/// Opens the sheet that gives [exercise] a video link, changes it or
/// takes it away. Any exercise can have one, also those of the library.
Future<void> showVideoLinkSheet(BuildContext context, Exercise exercise) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      builder: (context) => _VideoLinkSheet(exercise),
    );

class _VideoLinkSheet extends ConsumerStatefulWidget {
  const _VideoLinkSheet(this.exercise);

  final Exercise exercise;

  @override
  ConsumerState<_VideoLinkSheet> createState() => _VideoLinkSheetState();
}

class _VideoLinkSheetState extends ConsumerState<_VideoLinkSheet> {
  late final _link = TextEditingController(text: widget.exercise.videoUrl);
  var _showError = false;

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  Future<void> _set(String? link) async {
    await ref
        .read(exerciseRepositoryProvider)
        .setVideoUrl(widget.exercise.id, link);
    ref.invalidate(exerciseCatalogueProvider);
    if (mounted) Navigator.of(context).pop();
  }

  void _save() {
    final link = webUri(_link.text);
    if (link == null) {
      setState(() => _showError = true);
    } else {
      _set(link.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.libVideoLink,
                style: AppText.detailTitle.copyWith(color: c.tx, fontSize: 22),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.libVideoSheetBody,
                style: AppText.bodySm.copyWith(color: c.mu),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('exercise_video_link'),
                controller: _link,
                autofocus: true,
                keyboardType: TextInputType.url,
                autocorrect: false,
                onSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  hintText: l10n.libVideoHint,
                  errorText: _showError ? l10n.exVideoInvalid : null,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _save, child: Text(l10n.actionSave)),
              if (widget.exercise.videoUrl != null)
                TextButton(
                  onPressed: () => _set(null),
                  style: TextButton.styleFrom(foregroundColor: c.rd),
                  child: Text(l10n.libVideoRemove),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
