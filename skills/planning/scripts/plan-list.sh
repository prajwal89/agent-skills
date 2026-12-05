#!/usr/bin/env bash
# plan-list.sh
# List implementation plans with status, progress, and the next open phase.
#
# Usage:
#   bash plan-list.sh [PLANS_DIR] [options]
#
# Options:
#   --status=LIST   Only these statuses, comma separated (default: active,blocked,proposed)
#   --tag=NAME      Only plans whose front matter tags include NAME
#   --stale=DAYS    Only plans whose front matter updated date is DAYS or more old
#   --grep=TEXT     Only plans whose README contains TEXT (case insensitive)
#   --all           Include complete, superseded, and abandoned plans
#   --help          Show this help
#
# Examples:
#   bash plan-list.sh
#   bash plan-list.sh --status=proposed --stale=30
#   bash plan-list.sh --tag=seo --grep=cache
#
# The script is dependency-free and reads only the plan README files. It does
# not validate them; run ./plan-lint.sh for that.

set -u

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
DIR=""
STATUS_FILTER=""
TAG_FILTER=""
STALE_DAYS=""
GREP=""
SHOW_ALL=0

usage() {
  cat <<'EOF'
List implementation plans with status, progress, and the next open phase.

Usage:
  bash plan-list.sh [PLANS_DIR] [options]

Options:
  --status=LIST   Only these statuses, comma separated (default: active,blocked,proposed)
  --tag=NAME      Only plans whose front matter tags include NAME
  --stale=DAYS    Only plans whose front matter updated date is DAYS or more old
  --grep=TEXT     Only plans whose README contains TEXT (case insensitive)
  --all           Include complete, superseded, and abandoned plans
  --help          Show this help

Examples:
  bash plan-list.sh
  bash plan-list.sh --status=proposed --stale=30
  bash plan-list.sh --tag=seo --grep=cache
EOF
}

# GNU date first, then BSD date. Prints nothing when the value is unparseable.
to_epoch() {
  date -d "$1" +%s 2>/dev/null || date -j -f "%Y-%m-%d" "$1" +%s 2>/dev/null || true
}

while [ $# -gt 0 ]; do
  case "$1" in
    --status=*) STATUS_FILTER="${1#*=}" ;;
    --tag=*) TAG_FILTER="${1#*=}" ;;
    --stale=*) STALE_DAYS="${1#*=}" ;;
    --grep=*) GREP="${1#*=}" ;;
    --all) SHOW_ALL=1 ;;
    --help | -h)
      usage
      exit 0
      ;;
    -*)
      printf 'Unknown option: %s\n\n' "$1" >&2
      usage >&2
      exit 2
      ;;
    *) DIR="$1" ;;
  esac
  shift
done

# Default to the plans directory of the current project, then to the project
# that contains this script when it is installed under .agents/skills/.
if [ -z "$DIR" ]; then
  if [ -d "$PWD/docs/plans" ]; then
    DIR="$PWD/docs/plans"
  else
    ROOT=$(cd "$SCRIPT_DIR/../../../.." 2>/dev/null && pwd)
    [ -n "$ROOT" ] || ROOT=$(pwd)
    DIR="$ROOT/docs/plans"
  fi
fi

if [ ! -d "$DIR" ]; then
  printf 'Plans directory not found: %s\n' "$DIR" >&2
  exit 1
fi

EFFECTIVE_STATUS=$(printf '%s' "$STATUS_FILTER" | tr -d ' ')
if [ -z "$EFFECTIVE_STATUS" ] && [ "$SHOW_ALL" -eq 0 ]; then
  EFFECTIVE_STATUS="active,blocked,proposed"
fi

front_matter() {
  awk 'NR == 1 && $0 == "---" { inside = 1; next }
       inside && $0 == "---" { exit }
       inside { print }' "$1"
}

fm_value() {
  local file="$1" key="$2"
  front_matter "$file" |
    grep -m1 "^${key}:" |
    sed -E "s/^${key}:[[:space:]]*//; s/^\"//; s/\"[[:space:]]*$//"
}

fm_tags() {
  front_matter "$1" | awk '
    /^tags:/ {
      if ($0 ~ /^tags:[[:space:]]*\[\][[:space:]]*$/) { exit }
      if ($0 ~ /\[/) {
        sub(/^tags:[[:space:]]*\[/, "")
        sub(/\].*$/, "")
        gsub(/,/, "\n")
        print
        exit
      }
      flag = 1
      next
    }
    /^[A-Za-z_]+:/ { flag = 0 }
    flag && /^[[:space:]]+- / {
      sub(/^[[:space:]]+-[[:space:]]*/, "")
      gsub(/^"|"$/, "")
      print
    }
  '
}

matches_status() {
  [ -z "$EFFECTIVE_STATUS" ] && return 0
  case ",$EFFECTIVE_STATUS," in
    *",$1,"*) return 0 ;;
  esac
  return 1
}

ROWS=$(mktemp)
trap 'rm -f "$ROWS"' EXIT

for folder in "$DIR"/[0-9][0-9][0-9]-*; do
  [ -d "$folder" ] || continue
  readme="$folder/README.md"
  [ -f "$readme" ] || continue

  name=$(basename "$folder")
  status=$(fm_value "$readme" status)
  updated=$(fm_value "$readme" updated)
  title=$(fm_value "$readme" title)

  matches_status "$status" || continue

  if [ -n "$TAG_FILTER" ]; then
    fm_tags "$readme" | grep -qxF -- "$TAG_FILTER" || continue
  fi

  if [ -n "$STALE_DAYS" ]; then
    updated_ts=$(to_epoch "$updated")
    [ -n "$updated_ts" ] || continue
    age_days=$(( ($(date +%s) - updated_ts) / 86400 ))
    [ "$age_days" -ge "$STALE_DAYS" ] || continue
  fi

  if [ -n "$GREP" ]; then
    grep -qiF -- "$GREP" "$readme" || continue
  fi

  summary=$(grep -m1 -E '^\*\*[0-9]+ of [0-9]+ phases complete' "$readme" || true)
  if [ -z "$summary" ]; then
    progress="-"
  else
    progress=$(printf '%s' "$summary" | sed -E 's/^\*\*([0-9]+ of [0-9]+ phases).*/\1/')
  fi

  next=$(grep -m1 -E '^- \[ \] Phase' "$readme" || true)
  if [ -z "$next" ]; then
    next="-"
  else
    next=$(printf '%s' "$next" | sed -E 's/^- \[ \] //; s/ \(.*$//' | tr '\t' ' ')
    if [ "${#next}" -gt 46 ]; then
      next="${next:0:43}..."
    fi
  fi

  case "$status" in
    active) rank=1 ;;
    blocked) rank=2 ;;
    proposed) rank=3 ;;
    complete) rank=4 ;;
    superseded) rank=5 ;;
    abandoned) rank=6 ;;
    *) rank=9 ;;
  esac

  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
    "$rank" "$name" "$status" "$updated" "$progress" "$next" "$title" >>"$ROWS"
done

count=$(wc -l <"$ROWS" | tr -d ' ')

if [ "$count" -eq 0 ]; then
  printf 'No plans matched.\n'
  exit 0
fi

printf '%-44s  %-10s  %-10s  %-16s  %-46s  %s\n' \
  "Plan" "Status" "Updated" "Progress" "Next open phase" "Title"
printf '%-44s  %-10s  %-10s  %-16s  %-46s  %s\n' \
  "--------------------------------------------" "----------" "----------" "----------------" \
  "----------------------------------------------" "----------------------------------------"

sort -t $'\t' -k1,1n -k2,2 "$ROWS" |
  while IFS=$'\t' read -r _rank name status updated progress next title; do
    printf '%-44s  %-10s  %-10s  %-16s  %-46s  %s\n' \
      "$name" "$status" "$updated" "$progress" "$next" "$title"
  done

printf '\n%d plan(s) shown.\n' "$count"
