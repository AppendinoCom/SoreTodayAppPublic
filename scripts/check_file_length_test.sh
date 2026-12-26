#!/usr/bin/env bash
# Runs check_file_length.sh and fails if it writes anything to stderr: a stray line break in its
# `git ls-files` call once ran the db/ and web/ patterns as a command ("db/*.dart: No such file").
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

err=$(mktemp)
trap 'rm -f "$err"' EXIT
scripts/check_file_length.sh 2>"$err"
if [ -s "$err" ]; then
  echo "check_file_length.sh wrote to stderr:" >&2
  cat "$err" >&2
  exit 1
fi
