#!/usr/bin/env bash
# File length check (docs/ENGINEERING_STANDARDS.md §1).
#
#   - a file over 1000 lines that is not in .file-length-allowlist  -> error
#   - a file in the allowlist with more lines than recorded there   -> error (allowlisted files must not grow)
#   - a file over 400 lines                                         -> warning only
#
# Checks the git-tracked code of app/, api/ and db/ (.dart .ts .tsx .js .py .sh .sql) and of web/ (.js .css .html); generated code
# (*.g.dart, *.freezed.dart, **/generated/**) and SQL migrations (**/migrations/**) are skipped.
# Allowlist format: one `path line_count` per line; `#` starts a comment.
set -euo pipefail

HARD=1000
SOFT=400

cd "$(dirname "${BASH_SOURCE[0]}")/.."
allowlist=".file-length-allowlist"

errors=0
warnings=0

allowed_lines() { # path -> recorded line count, or empty
  [ -f "$allowlist" ] || return 0
  awk -v p="$1" '$1 !~ /^#/ && $1 == p { print $2; exit }' "$allowlist"
}

while IFS= read -r -d '' file; do
  case "$file" in
    *.g.dart | *.freezed.dart | */generated/* | */migrations/*) continue ;;
  esac
  [ -f "$file" ] || continue
  lines=$(awk 'END { print NR }' "$file")
  recorded=$(allowed_lines "$file")
  if [ -n "$recorded" ]; then
    if [ "$lines" -gt "$recorded" ]; then
      echo "ERROR: $file grew to $lines lines (allowlist: $recorded) - allowlisted files must not grow"
      errors=$((errors + 1))
    elif [ "$lines" -le "$HARD" ]; then
      echo "NOTE: $file is down to $lines lines - remove it from $allowlist"
    fi
  elif [ "$lines" -gt "$HARD" ]; then
    echo "ERROR: $file has $lines lines (limit $HARD) and is not in $allowlist"
    errors=$((errors + 1))
  fi
  if [ "$lines" -gt "$SOFT" ]; then
    echo "WARN:  $file has $lines lines (target $SOFT)"
    warnings=$((warnings + 1))
  fi
done < <(git ls-files -z -- \
  'app/*.dart' 'app/*.ts' 'app/*.tsx' 'app/*.js' 'app/*.py' 'app/*.sh' 'app/*.sql' \
  'api/*.dart' 'api/*.ts' 'api/*.tsx' 'api/*.js' 'api/*.py' 'api/*.sh' 'api/*.sql' \
  'db/*.dart' 'db/*.ts' 'db/*.tsx' 'db/*.js' 'db/*.py' 'db/*.sh' 'db/*.sql' \
  'web/*.js' 'web/*.css' 'web/*.html')

if [ -f "$allowlist" ]; then
  while read -r path _; do
    case "$path" in '' | '#'*) continue ;; esac
    [ -f "$path" ] || echo "NOTE: $allowlist lists $path, which no longer exists - remove the entry"
  done < "$allowlist"
fi

echo "check_file_length: $errors error(s), $warnings warning(s)"
[ "$errors" -eq 0 ]
