#!/usr/bin/env bash
# Every check of the repository: file length, the app (format, analysis, tests), the TypeScript packages
# (format, lint and borders between modules, types, tests) and the server's scripts. The tests bring their
# own Postgres; nothing has to run. One part: scripts/verify.sh app | code.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
part="${1:-all}"

app() (
  cd app
  dart format --output=none --set-exit-if-changed lib test
  flutter analyze
  flutter test
  # What a build can leave out.
  flutter test --dart-define=EXERCISE_MEDIA=off \
    test/features/exercises/video_stills_build_switch_test.dart
  flutter test --dart-define=SOURCE_LINK=off \
    test/features/settings/source_link_build_switch_test.dart
)

code() {
  corepack pnpm install --frozen-lockfile
  corepack pnpm format:check
  corepack pnpm lint
  corepack pnpm typecheck
  corepack pnpm test
  node --test deploy/*.test.mjs
}

scripts/check_file_length_test.sh
case "$part" in
  app) app ;;
  code) code ;;
  all) app && code ;;
  *) echo "usage: scripts/verify.sh [app|code]" >&2 && exit 2 ;;
esac
