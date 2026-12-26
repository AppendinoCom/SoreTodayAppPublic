import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../l10n/generated/app_localizations.dart';
import 'dataset_index.dart';

/// The dataset draws on white; so does the frame, in both themes.
const _ground = Color(0xFFFFFFFF);
const _ink = Color(0xFF6B6B6B);

/// One of the dataset's files filling its place, [placeholder] until it is
/// loaded and when it cannot be. [credit] stands over a loaded picture only.
class _Picture extends StatelessWidget {
  const _Picture(this.url, {required this.placeholder, required this.credit});

  final String url;
  final Widget placeholder;
  final Widget credit;

  @override
  Widget build(BuildContext context) => Image.network(
    url,
    key: ValueKey(url),
    fit: BoxFit.contain,
    filterQuality: FilterQuality.medium,
    gaplessPlayback: true,
    excludeFromSemantics: true,
    errorBuilder: (context, error, stackTrace) => placeholder,
    frameBuilder: (context, child, frame, wasSync) => frame == null && !wasSync
        ? placeholder
        : ColoredBox(
            color: _ground,
            child: Stack(fit: StackFit.expand, children: [child, credit]),
          ),
  );
}

/// The still of an exercise in a list.
class DatasetStill extends StatelessWidget {
  const DatasetStill({
    required this.picture,
    required this.placeholder,
    super.key,
  });

  final DatasetPicture picture;
  final Widget placeholder;

  @override
  Widget build(BuildContext context) => _Picture(
    picture.still,
    placeholder: placeholder,
    credit: const Align(
      alignment: Alignment.bottomCenter,
      child: FractionallySizedBox(
        widthFactor: 0.8,
        child: FittedBox(
          child: Text(datasetCredit, style: TextStyle(color: _ink)),
        ),
      ),
    ),
  );
}

/// The animation of an exercise, over and over. A tap stops it and another
/// lets it go on; with reduced motion on the device it stands still until
/// tapped.
class DatasetPictureView extends StatefulWidget {
  const DatasetPictureView({
    required this.picture,
    required this.placeholder,
    super.key,
  });

  final DatasetPicture picture;
  final Widget placeholder;

  @override
  State<DatasetPictureView> createState() => _DatasetPictureViewState();
}

class _DatasetPictureViewState extends State<DatasetPictureView> {
  /// What the lifter chose with a tap; until then the device decides.
  bool? _chosen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isPlaying = _chosen ?? !MediaQuery.disableAnimationsOf(context);
    final credit = Positioned(
      right: 10,
      bottom: 8,
      child: Text(
        datasetCredit,
        style: AppText.caption.copyWith(color: _ink, fontSize: 10),
      ),
    );
    final still = _Picture(
      widget.picture.still,
      placeholder: widget.placeholder,
      credit: credit,
    );
    return Semantics(
      button: true,
      label: isPlaying ? l10n.mediaPause : l10n.mediaPlay,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _chosen = !isPlaying),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (isPlaying)
              _Picture(
                widget.picture.animation,
                placeholder: still,
                credit: credit,
              )
            else
              still,
            Positioned(
              left: 10,
              bottom: 8,
              child: Icon(
                isPlaying
                    ? Icons.pause_circle_outline_rounded
                    : Icons.play_circle_outline_rounded,
                size: 20,
                color: _ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
