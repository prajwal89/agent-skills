#!/usr/bin/env bash
# audit-lint.sh
# Dependency-free structural checks for an audits tree laid out as
# <docs-root>/audits/{audit_type}/{YYYY-MM-DD}_{audit-name}/,
# where {audit-name} is kebab-case.
#
# Usage:
#   bash audit-lint.sh [AUDITS_DIR]
#   bash audit-lint.sh docs/audits
#
# Exit codes:
#   0 = no structural errors (warnings may exist)
#   1 = structural errors found
#
# The script checks structure, not the quality of the audits:
#   - audit_type folder names are kebab-case
#   - run folder names are YYYY-MM-DD_{audit-name} with a kebab-case
#     audit name (legacy date-only YYYY-MM-DD folders warn, not error)
#   - stray *-audit/ folders beside the audits root (warning)
#   - type folders with no runs (warning)
#   - missing audits index (warning)
#
# It assumes the {audit_type}/{YYYY-MM-DD}_{audit-name} layout under one
# audits root.
# Adjust the patterns below if the project uses a different convention.

set -u

DIR="${1:-docs/audits}"
INDEX_NAME="README.md"
ERRORS=0
WARNINGS=0
RUNS=0

error() {
  printf 'ERROR: %s\n' "$*"
  ERRORS=$((ERRORS + 1))
}

warn() {
  printf 'WARN:  %s\n' "$*"
  WARNINGS=$((WARNINGS + 1))
}

is_kebab() {
  case "$1" in
    *[!a-z0-9-]*|"") return 1 ;;
    -*|*-) return 1 ;;
    *--*) return 1 ;;
    *) return 0 ;;
  esac
}

is_date() {
  [[ $1 =~ ^[0-9]{4}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])$ ]]
}

# YYYY-MM-DD followed by one underscore and a kebab-case audit name:
# lowercase alphanumerics joined by single hyphens, nothing else.
is_dated_run() {
  [[ $1 =~ ^[0-9]{4}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])_[a-z0-9]+(-[a-z0-9]+)*$ ]]
}

if [ ! -d "$DIR" ]; then
  error "audits directory not found: $DIR"
  exit 1
fi

# Stray audit-like folders and files beside the audits root.
PARENT=$(dirname "$DIR")
for stray in "$PARENT"/*audit*/; do
  [ -d "$stray" ] || continue
  stray=${stray%/}
  [ "$stray" = "$DIR" ] && continue
  warn "stray audit folder beside the audits root: $stray (move its runs into $DIR/{audit_type}/{YYYY-MM-DD}_{audit-name}/)"
done
for stray in "$PARENT"/*audit*.md; do
  [ -e "$stray" ] || continue
  warn "stray audit file beside the audits root: $stray (move it into $DIR/{audit_type}/{YYYY-MM-DD}_{audit-name}/)"
done

# Type folders and run folders.
for type_path in "$DIR"/*/; do
  [ -d "$type_path" ] || continue
  type_path=${type_path%/}
  type_name=$(basename "$type_path")
  if ! is_kebab "$type_name"; then
    error "audit_type folder is not kebab-case: $type_path"
  fi

  type_runs=0
  for entry in "$type_path"/*; do
    [ -e "$entry" ] || continue
    entry_name=$(basename "$entry")
    if [ -d "$entry" ]; then
      if is_dated_run "$entry_name"; then
        type_runs=$((type_runs + 1))
        RUNS=$((RUNS + 1))
      elif is_date "$entry_name"; then
        warn "legacy date-only run folder (new runs use YYYY-MM-DD_{audit-name}): $entry"
        type_runs=$((type_runs + 1))
        RUNS=$((RUNS + 1))
      else
        error "run folder is not YYYY-MM-DD_{audit-name} with a kebab-case audit name: $entry"
      fi
    elif [ "$entry_name" != "$INDEX_NAME" ]; then
      warn "unexpected file in audit_type folder (indexes belong in $INDEX_NAME): $entry"
    fi
  done

  if [ "$type_runs" -eq 0 ]; then
    warn "audit_type folder has no run folders: $type_path"
  fi
done

# Unexpected files at the audits root.
for entry in "$DIR"/*; do
  [ -e "$entry" ] || continue
  [ -d "$entry" ] && continue
  entry_name=$(basename "$entry")
  if [ "$entry_name" != "$INDEX_NAME" ]; then
    warn "unexpected file at the audits root (indexes belong in $INDEX_NAME): $entry"
  fi
done

if [ "$RUNS" -gt 0 ] && [ ! -f "$DIR/$INDEX_NAME" ]; then
  warn "audits index not found: $DIR/$INDEX_NAME"
fi

if [ "$ERRORS" -gt 0 ]; then
  printf 'FAILED: %s structural errors, %s warnings, %s audit runs checked under %s\n' \
    "$ERRORS" "$WARNINGS" "$RUNS" "$DIR"
  exit 1
fi

printf 'OK: %s audit runs checked under %s (%s warnings)\n' \
  "$RUNS" "$DIR" "$WARNINGS"
exit 0
