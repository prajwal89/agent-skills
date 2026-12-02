#!/usr/bin/env bash
# adr-lint.sh
# Dependency-free structural checks for Architecture Decision Records.
#
# Usage:
#   bash adr-lint.sh [ADR_DIR]
#   bash adr-lint.sh docs/decisions
#
# Exit codes:
#   0 = no structural errors (warnings may exist)
#   1 = structural errors found
#
# The script checks structure, not the quality of the decision:
#   - filename pattern and heading number
#   - required metadata and sections
#   - known status prefixes
#   - supersession targets
#   - index rows and ADR files match, including link labels
#   - number gaps (warning)
#   - broken relative links (warning)
#
# It assumes one flat directory, four-digit numbers, and a README.md index.
# Adjust the variables below if the project uses a different convention.

set -u

DIR="${1:-docs/decisions}"
INDEX_NAME="README.md"
ERRORS=0
WARNINGS=0
FILES=0

error() {
  printf 'ERROR: %s\n' "$*"
  ERRORS=$((ERRORS + 1))
}

warn() {
  printf 'WARN:  %s\n' "$*"
  WARNINGS=$((WARNINGS + 1))
}

if [ ! -d "$DIR" ]; then
  error "ADR directory not found: $DIR"
  exit 1
fi

INDEX="$DIR/$INDEX_NAME"
if [ ! -f "$INDEX" ]; then
  error "ADR index not found: $INDEX"
fi

# Per-file checks.
for file in "$DIR"/*.md; do
  [ -e "$file" ] || continue
  name=$(basename "$file")
  [ "$name" = "$INDEX_NAME" ] && continue

  case "$name" in
    [0-9][0-9][0-9][0-9]-*.md) ;;
    *)
      error "$name: filename must be NNNN-kebab-case-title.md"
      continue
      ;;
  esac

  FILES=$((FILES + 1))
  num=${name%%-*}
  slug=${name#*-}
  slug=${slug%.md}

  case "$slug" in
    *[!a-z0-9-]*)
      error "$name: slug must use lowercase letters, digits, and hyphens"
      ;;
    *--* | -* | *-)
      error "$name: slug has an empty segment"
      ;;
  esac

  h1=$(head -n 1 "$file")
  case "$h1" in
    "# $num. "*) ;;
    *) error "$name: first line must start with '# $num. ' (found: $h1)" ;;
  esac

  grep -q '^- \*\*Status:\*\* ' "$file" ||
    error "$name: missing '- **Status:** ...'"
  grep -Eq '^- \*\*Date:\*\* [0-9]{4}-[0-9]{2}-[0-9]{2}' "$file" ||
    error "$name: missing '- **Date:** YYYY-MM-DD'"
  grep -q '^- \*\*Related:\*\* ' "$file" ||
    warn "$name: missing '- **Related:** ...'"

  for section in Context Decision Consequences; do
    grep -q "^## $section$" "$file" ||
      error "$name: missing '## $section'"
  done

  status=$(grep -m1 '^- \*\*Status:\*\* ' "$file" | sed 's/^- \*\*Status:\*\* //')
  lower=$(printf '%s' "$status" | tr '[:upper:]' '[:lower:]')

  case "$lower" in
    proposed* | accepted* | superseded* | deprecated* | rejected* | withdrawn*) ;;
    *) warn "$name: unrecognised status '$status'" ;;
  esac

  case "$lower" in
    *supersed* | *deprecat*)
      for ref in $(printf '%s\n' "$status" | grep -oE '[0-9]{4}' | grep -vE '^(19|20)[0-9]{2}$'); do
        if ! ls "$DIR/$ref"-*.md >/dev/null 2>&1; then
          error "$name: status names ADR $ref, but no such file exists"
        fi
      done
      ;;
  esac

  # Index parity: every ADR file needs a row that links to it.
  if [ -f "$INDEX" ]; then
    grep -qF "($name)" "$INDEX" ||
      error "$name: no index row links to it in $INDEX_NAME"
  fi

  # Relative links are warnings so pre-existing vaults can be adopted gradually.
  while IFS= read -r link; do
    case "$link" in
      http://* | https://* | mailto:* | '#'*) continue ;;
    esac
    target=${link%%#*}
    [ -z "$target" ] && continue
    if [ ! -e "$DIR/$target" ]; then
      warn "$name: broken relative link '$link'"
    fi
  done < <(grep -oE '\]\([^)]+\)' "$file" 2>/dev/null | sed 's/^](//; s/)$//')
done

# Index rows: label and target must agree, and the target must exist.
if [ -f "$INDEX" ]; then
  while IFS= read -r link; do
    label=${link%%]*}
    label=${label#\[}
    target=${link#*\(}
    target=${target%)}
    target_num=${target%%-*}

    if [ "$label" != "$target_num" ]; then
      error "$INDEX_NAME: row [$label] links to $target; the number does not match"
    fi
    if [ ! -f "$DIR/$target" ]; then
      error "$INDEX_NAME: row [$label] links to missing file $target"
    fi
  done < <(grep -oE '\[[0-9]{4}\]\([0-9]{4}-[^)]+\.md\)' "$INDEX")
fi

# Number gaps. A gap is a warning, not an error: investigate it, do not fill it.
prev_int=0
prev_label=""
for n in $(
  for file in "$DIR"/[0-9][0-9][0-9][0-9]-*.md; do
    [ -e "$file" ] || continue
    basename "$file" | cut -d- -f1
  done | sort -u
); do
  n_int=$((10#$n))
  if [ -z "$prev_label" ]; then
    if [ "$n_int" -gt 1 ]; then
      warn "number sequence starts at $n, not 0001"
    fi
  elif [ "$n_int" -ne $((prev_int + 1)) ]; then
    warn "number gap between $prev_label and $n"
  fi
  prev_int=$n_int
  prev_label=$n
done

printf '\nChecked %d ADR file(s) in %s\n' "$FILES" "$DIR"
if [ "$ERRORS" -gt 0 ]; then
  printf '%d error(s), %d warning(s)\n' "$ERRORS" "$WARNINGS"
  exit 1
fi

printf 'OK, %d warning(s)\n' "$WARNINGS"
exit 0
