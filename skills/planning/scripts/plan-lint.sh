#!/usr/bin/env bash
# plan-lint.sh
# Dependency-free structural checks for numbered implementation plans.
#
# Usage:
#   bash plan-lint.sh [PLANS_DIR]
#   bash plan-lint.sh docs/plans
#
# Exit codes:
#   0 = no structural errors (warnings may exist)
#   1 = structural errors found
#
# The script checks the plan registry, front matter, progress counts, chapter
# links, and registry parity. It does not judge whether the plan is good.
#
# It assumes one flat directory, three-digit plan numbers, two-digit chapter
# prefixes, a README.md per plan, and a README.md registry.

set -u

DIR="${1:-docs/plans}"
INDEX_NAME="README.md"
ERRORS=0
WARNINGS=0
PLANS=0

error() {
  printf 'ERROR: %s\n' "$*"
  ERRORS=$((ERRORS + 1))
}

warn() {
  printf 'WARN:  %s\n' "$*"
  WARNINGS=$((WARNINGS + 1))
}

if [ ! -d "$DIR" ]; then
  error "plans directory not found: $DIR"
  exit 1
fi

INDEX="$DIR/$INDEX_NAME"
if [ ! -f "$INDEX" ]; then
  error "plan registry not found: $INDEX"
fi

ROOT=$(cd "$DIR/../.." 2>/dev/null && pwd)
[ -n "$ROOT" ] || ROOT=$(pwd)

# GNU date first, then BSD date. Prints nothing when the value is unparseable.
to_epoch() {
  date -d "$1" +%s 2>/dev/null || date -j -f "%Y-%m-%d" "$1" +%s 2>/dev/null || true
}

# Print only the YAML front matter, without the delimiters.
front_matter() {
  awk 'NR == 1 && $0 == "---" { inside = 1; next }
       inside && $0 == "---" { exit }
       inside { print }' "$1"
}

# Read a scalar front matter value. Handles quoted and unquoted scalars.
front_matter_value() {
  local file="$1" key="$2"
  front_matter "$file" |
    grep -m1 "^${key}:" |
    sed "s/^${key}: *//; s/^\"//; s/\"$//; s/ *$//"
}

# Read a simple YAML list under a key: two-space indent, "- value" entries.
front_matter_list() {
  local file="$1" key="$2"
  front_matter "$file" | awk -v key="$key" '
    $0 ~ "^" key ":" {
      if ($0 ~ /\[\]/) { exit }
      flag = 1
      next
    }
    /^[a-zA-Z_]+:/ { flag = 0 }
    flag && /^  - / {
      sub(/^  - */, "")
      gsub(/^"|"$/, "")
      print
    }
  '
}

# Per-plan checks.
for folder in "$DIR"/[0-9][0-9][0-9]-*; do
  [ -d "$folder" ] || continue
  name=$(basename "$folder")
  num=${name%%-*}
  slug=${name#*-}

  case "$slug" in
    *[!a-z0-9-]*)
      error "$name: slug must use lowercase letters, digits, and hyphens"
      ;;
    *--* | -* | *-)
      error "$name: slug has an empty segment"
      ;;
  esac

  readme="$folder/$INDEX_NAME"
  if [ ! -f "$readme" ]; then
    error "$name: missing $INDEX_NAME"
    continue
  fi

  PLANS=$((PLANS + 1))

  first=$(head -n 1 "$readme")
  if [ "$first" != "---" ]; then
    error "$name: README must start with YAML front matter"
  fi
  end=$(awk 'NR > 1 && $0 == "---" { print NR; exit }' "$readme")
  if [ -z "${end:-}" ]; then
    error "$name: front matter has no closing '---'"
  fi

  for key in title description plan status created updated; do
    value=$(front_matter_value "$readme" "$key")
    if [ -z "$value" ]; then
      error "$name: front matter missing '$key'"
    fi
  done

  plan_num=$(front_matter_value "$readme" plan)
  if [ -n "$plan_num" ] && [ "$plan_num" != "$num" ]; then
    error "$name: front matter plan '$plan_num' does not match folder $num"
  fi

  title=$(front_matter_value "$readme" title)
  h1=$(grep -m1 '^# ' "$readme" | sed 's/^# //')
  if [ -n "$title" ] && [ "$title" != "$h1" ]; then
    error "$name: front matter title '$title' does not match H1 '$h1'"
  fi

  status=$(front_matter_value "$readme" status)
  case "$status" in
    proposed | active | blocked | complete | superseded | abandoned) ;;
    *) error "$name: invalid status '$status'" ;;
  esac

  created=$(front_matter_value "$readme" created)
  updated=$(front_matter_value "$readme" updated)
  date_re='^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
  printf '%s' "$created" | grep -Eq "$date_re" ||
    error "$name: created '$created' is not YYYY-MM-DD"
  printf '%s' "$updated" | grep -Eq "$date_re" ||
    error "$name: updated '$updated' is not YYYY-MM-DD"
  if [ -n "$created" ] && [ -n "$updated" ] && [[ "$updated" < "$created" ]]; then
    warn "$name: updated '$updated' is older than created '$created'"
  fi

  superseded_by=$(front_matter_value "$readme" superseded_by)
  if [ "$status" = "superseded" ]; then
    if [ -z "$superseded_by" ] || [ "$superseded_by" = "null" ]; then
      error "$name: status is superseded but superseded_by is empty"
    elif [ ! -d "$DIR/$superseded_by" ]; then
      error "$name: superseded_by '$superseded_by' is not a plan folder"
    fi
  elif [ -n "$superseded_by" ] && [ "$superseded_by" != "null" ]; then
    warn "$name: superseded_by is set but status is '$status'"
  fi

  for related in $(front_matter_list "$readme" related_plans); do
    if [ ! -d "$DIR/$related" ]; then
      warn "$name: related plan '$related' not found"
    fi
  done

  for rel in $(front_matter_list "$readme" related_decisions); do
    case "$rel" in
      *.md)
        if [ ! -f "$ROOT/$rel" ] && [ ! -f "$folder/$rel" ]; then
          warn "$name: related decision '$rel' not found"
        fi
        ;;
    esac
  done

  for old in $(front_matter_list "$readme" supersedes); do
    if [ ! -d "$DIR/$old" ]; then
      warn "$name: supersedes '$old' but no such plan folder exists"
    fi
  done

  for section in '## Progress' '## Plan map' '## Change log'; do
    if ! grep -qF "$section" "$readme"; then
      error "$name: missing '$section'"
    fi
  done
  if ! grep -qF '## How to use this plan' "$readme"; then
    warn "$name: missing '## How to use this plan'"
  fi
  if ! grep -qF '## At a glance' "$readme"; then
    warn "$name: missing '## At a glance'"
  fi
  if ! grep -qF '## Related' "$readme"; then
    warn "$name: missing '## Related'"
  fi
  if ! grep -qE '^## Decisions (locked|required)' "$readme"; then
    warn "$name: missing '## Decisions locked' or '## Decisions required'"
  fi

  ticked=0
  total=0
  summary=$(grep -m1 '^\*\*[0-9][0-9]* of [0-9][0-9]* phases complete' "$readme")
  if [ -z "$summary" ]; then
    error "$name: missing '**N of M phases complete.**' summary"
    summary_n=""
    summary_m=""
  else
    summary_n=$(printf '%s' "$summary" | sed -n 's/^\*\*\([0-9][0-9]*\) of \([0-9][0-9]*\) phases complete.*/\1/p')
    summary_m=$(printf '%s' "$summary" | sed -n 's/^\*\*\([0-9][0-9]*\) of \([0-9][0-9]*\) phases complete.*/\2/p')
    ticked=$(grep -c '^- \[x\] Phase' "$readme" || true)
    total=$(grep -cE '^- \[(x| )\] Phase' "$readme" || true)

    if [ "$summary_n" -ne "$ticked" ]; then
      error "$name: summary says $summary_n ticked, but $ticked phase boxes are ticked"
    fi
    if [ "$summary_m" -ne "$total" ]; then
      error "$name: summary says $summary_m phases, but $total phase boxes exist"
    fi
    if [ "$status" = "complete" ] && { [ "$ticked" -ne "$total" ] || [ "$summary_n" -ne "$summary_m" ]; }; then
      error "$name: status is complete but progress is $summary_n of $summary_m ($ticked/$total boxes)"
    fi
  fi

  if [ "$status" = "proposed" ] && [ "$ticked" -gt 0 ]; then
    error "$name: status is proposed but $ticked phase(s) are ticked; use active"
  fi
  if [ "$status" = "active" ] && [ "$ticked" -eq 0 ]; then
    warn "$name: status is active but no phase is ticked"
  fi
  if [ "$status" = "active" ] && [ -n "$updated" ]; then
    updated_ts=$(to_epoch "$updated")
    if [ -n "$updated_ts" ]; then
      age_days=$(( ($(date +%s) - updated_ts) / 86400 ))
      if [ "$age_days" -gt 30 ]; then
        warn "$name: status is active but updated $age_days days ago"
      fi
    fi
  fi

  # Chapters must be linked, and README chapter links must resolve.
  map_targets=$(grep -oE '\]\(\./[0-9][0-9]-[^)]+\.md\)' "$readme" |
    sed 's/^](\.\///; s/)$//' | sort -u)
  chapter_files=$(for f in "$folder"/[0-9][0-9]-*.md; do
    [ -e "$f" ] && basename "$f"
  done | sort)

  for chapter in $chapter_files; do
    if ! printf '%s\n' "$map_targets" | grep -qxF "$chapter"; then
      error "$name: chapter '$chapter' is not linked from the README"
    fi
  done
  for target in $map_targets; do
    if [ ! -f "$folder/$target" ]; then
      error "$name: README links to missing chapter '$target'"
    fi
  done

  for f in "$folder"/*.md; do
    [ -e "$f" ] || continue
    base=$(basename "$f")
    [ "$base" = "$INDEX_NAME" ] && continue
    case "$base" in
      [0-9][0-9]-*.md) ;;
      *) warn "$name: '$base' is not a numbered chapter" ;;
    esac
  done

  missing_parent=0
  for f in "$folder"/[0-9][0-9]-*.md; do
    [ -e "$f" ] || continue
    if ! grep -qF '**Parent plan:**' "$f"; then
      missing_parent=$((missing_parent + 1))
    fi
  done
  if [ "$missing_parent" -gt 0 ]; then
    warn "$name: $missing_parent chapter(s) missing a parent plan link"
  fi

  # Registry parity. Status, date, and progress are compared separately.
  if [ -f "$INDEX" ]; then
    row=$(grep -F "](./$name/README.md)" "$INDEX" | head -1)
    if [ -z "$row" ]; then
      error "$name: no registry row in $INDEX_NAME"
    else
      reg_status=$(printf '%s\n' "$row" | awk -F'|' '{ gsub(/^ +| +$/, "", $4); print $4 }')
      reg_updated=$(printf '%s\n' "$row" | awk -F'|' '{ gsub(/^ +| +$/, "", $5); print $5 }')
      reg_progress=$(printf '%s\n' "$row" | awk -F'|' '{ gsub(/^ +| +$/, "", $6); print $6 }')

      if [ -n "$status" ] && [ "$reg_status" != "$status" ]; then
        error "$name: registry status '$reg_status' does not match plan '$status'"
      fi
      if [ -n "$updated" ] && [ "$reg_updated" != "$updated" ]; then
        error "$name: registry updated '$reg_updated' does not match plan '$updated'"
      fi
      if [ -n "$summary_n" ] && [ -n "$summary_m" ]; then
        expected_progress="$summary_n of $summary_m phases"
        if [ "$reg_progress" != "$expected_progress" ]; then
          error "$name: registry progress '$reg_progress' does not match plan '$expected_progress'"
        fi
      fi
    fi
  fi

  # Broken relative links in the README and chapters, skipping code fences.
  for file in "$readme" "$folder"/[0-9][0-9]-*.md; do
    [ -f "$file" ] || continue
    base=$(basename "$file")
    while IFS= read -r link; do
      case "$link" in
        http://* | https://* | mailto:* | '#'*) continue ;;
      esac
      target=${link%%#*}
      [ -z "$target" ] && continue
      if [ ! -e "$(dirname "$file")/$target" ]; then
        warn "$name/$base: broken relative link '$link'"
      fi
    done < <(
      awk 'BEGIN { code = 0 } /^```/ { code = !code; next } !code { print }' "$file" |
        grep -oE '\]\([^)]+\)' 2>/dev/null | sed 's/^](//; s/)$//'
    )
  done
done

# Registry rows must point to a real folder and a matching number.
if [ -f "$INDEX" ]; then
  while IFS= read -r row; do
    target=$(printf '%s\n' "$row" | sed -n 's/.*](\.\/\([^)]*\)\/README\.md).*/\1/p')
    label=$(printf '%s\n' "$row" | sed -n 's/^| \[\([0-9][0-9][0-9]\)\].*/\1/p')
    [ -n "$target" ] || continue
    target_num=${target%%-*}
    if [ "$label" != "$target_num" ]; then
      error "$INDEX_NAME: row [$label] links to $target; the number does not match"
    fi
    if [ ! -d "$DIR/$target" ]; then
      error "$INDEX_NAME: row [$label] links to missing folder $target"
    fi
  done < <(grep -E '^\| \[[0-9][0-9][0-9]\]' "$INDEX")
fi

# Duplicate and missing numbers. Gaps are warnings, not errors.
dup_numbers=$(for folder in "$DIR"/[0-9][0-9][0-9]-*; do
  [ -d "$folder" ] || continue
  basename "$folder" | cut -d- -f1
done | sort | uniq -d)
for n in $dup_numbers; do
  error "duplicate plan number $n"
done

prev_int=-1
prev_label=""
for n in $(
  for folder in "$DIR"/[0-9][0-9][0-9]-*; do
    [ -d "$folder" ] || continue
    basename "$folder" | cut -d- -f1
  done | sort -u
); do
  n_int=$((10#$n))
  if [ "$prev_int" -eq -1 ]; then
    if [ "$n_int" -ne 0 ]; then
      warn "number sequence starts at $n, not 000"
    fi
  elif [ "$n_int" -ne $((prev_int + 1)) ]; then
    warn "number gap between $prev_label and $n"
  fi
  prev_int=$n_int
  prev_label=$n
done

printf '\nChecked %d plan(s) in %s\n' "$PLANS" "$DIR"
if [ "$ERRORS" -gt 0 ]; then
  printf '%d error(s), %d warning(s)\n' "$ERRORS" "$WARNINGS"
  exit 1
fi

printf 'OK, %d warning(s)\n' "$WARNINGS"
exit 0
