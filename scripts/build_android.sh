#!/usr/bin/env bash
# Builds the Android debug APK of app/ (app/build/app/outputs/flutter-apk/app-debug.apk). Kept out of
# verify.sh, which must stay fast: a cold Gradle build takes minutes. See docs/ANDROID.md.
#
#   scripts/build_android.sh            debug APK
#   scripts/build_android.sh --profile  profile APK for arm64 (AOT, starts fast on an emulator)
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../app"

mode="--debug"
extra=()
if [[ "${1:-}" == "--profile" ]]; then
  mode="--profile"
  extra=(--target-platform android-arm64)
fi

flutter pub get
flutter build apk "$mode" ${extra[@]+"${extra[@]}"}
