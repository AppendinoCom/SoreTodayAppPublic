import 'package:flutter/widgets.dart';

import '../../domain/settings/app_language.dart';

/// The iPhone's own fonts for the scripts Geist has no glyphs of. They are
/// named so that Chinese is never drawn with Japanese forms or the other
/// way round: the two share their characters. Android's fonts for these
/// scripts have no names; there the text's locale picks the right one,
/// which every `Text` takes from the app (`MaterialApp.locale`).
List<String> scriptFontsOf(AppLanguage language) => switch (language) {
  AppLanguage.zh => const ['PingFang SC'],
  AppLanguage.ja => const ['Hiragino Sans'],
  AppLanguage.ko => const ['Apple SD Gothic Neo'],
  AppLanguage.hi => const ['Kohinoor Devanagari'],
  _ => const [],
};

/// Gives the first and the last line of every text the whole height of
/// their font in Hindi. The app's tight line heights fit Latin letters and
/// would cut the marks Devanagari has above and below its letters.
class ScriptLineRoom extends StatelessWidget {
  const ScriptLineRoom({
    required this.language,
    required this.child,
    super.key,
  });

  final AppLanguage language;
  final Widget child;

  @override
  Widget build(BuildContext context) => DefaultTextHeightBehavior(
    textHeightBehavior: language == AppLanguage.hi
        ? const TextHeightBehavior(
            applyHeightToFirstAscent: false,
            applyHeightToLastDescent: false,
          )
        : const TextHeightBehavior(),
    child: child,
  );
}
