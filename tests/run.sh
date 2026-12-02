#!/usr/bin/env bash
# Fixture tests for adr-lint.sh and bootstrap.sh.
#
# Usage:
#   bash tests/run.sh
#
# Exit codes: 0 = all passed, 1 = at least one failure.
set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd)
LINT="$ROOT/skills/architecture-decision-records/scripts/adr-lint.sh"
BOOTSTRAP="$ROOT/skills/architecture-decision-records/scripts/bootstrap.sh"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

PASS=0
FAIL=0

ok() {
  PASS=$((PASS + 1))
  printf 'ok   %s\n' "$1"
}

bad() {
  FAIL=$((FAIL + 1))
  printf 'FAIL %s\n' "$1"
}

# write_adr <path> <number> <title> [status]
write_adr() {
  path=$1
  num=$2
  title=$3
  status=${4:-Accepted}
  {
    printf '# %s. %s\n\n' "$num" "$title"
    printf -- '- **Status:** %s\n' "$status"
    printf -- '- **Date:** 2026-01-01\n'
    printf -- '- **Related:** `src/example.js`\n'
    printf '\n## Context\n\nContext.\n\n## Decision\n\nDecision.\n\n## Consequences\n\nConsequences.\n'
  } > "$path"
}

# write_index <path> <row>...
write_index() {
  path=$1
  shift
  {
    printf '# Architecture decision records\n\n'
    printf '| ADR | Decision | Status |\n| --- | --- | --- |\n'
    for row in "$@"; do
      printf '%s\n' "$row"
    done
  } > "$path"
}

# check <name> <expected exit> <expected text> <ADR dir>
check() {
  name=$1
  want=$2
  needle=$3
  dir=$4
  if out=$(bash "$LINT" "$dir" 2>&1); then
    code=0
  else
    code=$?
  fi
  if [ "$code" -ne "$want" ]; then
    bad "$name (exit $code, wanted $want)"
    printf '%s\n' "$out" | sed 's/^/     /'
    return
  fi
  if [ -n "$needle" ] && ! printf '%s' "$out" | grep -qF "$needle"; then
    bad "$name (output missing: $needle)"
    printf '%s\n' "$out" | sed 's/^/     /'
    return
  fi
  ok "$name"
}

# 1. A valid set passes.
valid="$WORK/valid"
mkdir -p "$valid"
write_adr "$valid/0001-record-architecture-decisions.md" 0001 "Record architecture decisions"
write_index "$valid/README.md" "| [0001](0001-record-architecture-decisions.md) | Record architecture decisions | Accepted |"
check "valid set passes" 0 "OK" "$valid"

# 2. An ADR with no index row fails.
rowless="$WORK/rowless"
mkdir -p "$rowless"
write_adr "$rowless/0001-record-architecture-decisions.md" 0001 "Record architecture decisions"
write_index "$rowless/README.md"
check "missing index row fails" 1 "no index row" "$rowless"

# 3. An index label that disagrees with its target fails.
mismatch="$WORK/mismatch"
mkdir -p "$mismatch"
write_adr "$mismatch/0001-record-architecture-decisions.md" 0001 "Record architecture decisions"
write_index "$mismatch/README.md" "| [0002](0001-record-architecture-decisions.md) | Record architecture decisions | Accepted |"
check "index label mismatch fails" 1 "does not match" "$mismatch"

# 4. A missing required section fails.
sections="$WORK/sections"
mkdir -p "$sections"
write_adr "$sections/0001-record-architecture-decisions.md" 0001 "Record architecture decisions"
# Remove the Consequences heading and body.
grep -v '^## Consequences$' "$sections/0001-record-architecture-decisions.md" | grep -v '^Consequences\.$' > "$sections/tmp"
mv "$sections/tmp" "$sections/0001-record-architecture-decisions.md"
write_index "$sections/README.md" "| [0001](0001-record-architecture-decisions.md) | Record architecture decisions | Accepted |"
check "missing section fails" 1 "missing '## Consequences'" "$sections"

# 5. A superseded status naming a missing ADR fails.
chain="$WORK/chain"
mkdir -p "$chain"
write_adr "$chain/0001-record-architecture-decisions.md" 0001 "Record architecture decisions" "Superseded by ADR-0042"
write_index "$chain/README.md" "| [0001](0001-record-architecture-decisions.md) | Record architecture decisions | Superseded by 0042 |"
check "missing supersession target fails" 1 "no such file exists" "$chain"

# 6. A number gap warns but does not fail.
gap="$WORK/gap"
mkdir -p "$gap"
write_adr "$gap/0001-record-architecture-decisions.md" 0001 "Record architecture decisions"
write_adr "$gap/0003-second-decision.md" 0003 "Second decision"
write_index "$gap/README.md" \
  "| [0001](0001-record-architecture-decisions.md) | Record architecture decisions | Accepted |" \
  "| [0003](0003-second-decision.md) | Second decision | Accepted |"
check "number gap only warns" 0 "number gap" "$gap"

# 7. A missing Related line warns but does not fail.
related="$WORK/related"
mkdir -p "$related"
{
  printf '# 0001. Record architecture decisions\n\n'
  printf -- '- **Status:** Accepted\n'
  printf -- '- **Date:** 2026-01-01\n'
  printf '\n## Context\n\nContext.\n\n## Decision\n\nDecision.\n\n## Consequences\n\nConsequences.\n'
} > "$related/0001-record-architecture-decisions.md"
write_index "$related/README.md" "| [0001](0001-record-architecture-decisions.md) | Record architecture decisions | Accepted |"
check "missing Related only warns" 0 "missing '- **Related:**" "$related"

# 8. bootstrap creates a set that lints clean, and is idempotent.
boot="$WORK/boot"
mkdir -p "$boot"
if bash "$BOOTSTRAP" "$boot" > "$WORK/boot-first.log" 2>&1; then
  ok "bootstrap runs"
else
  bad "bootstrap runs"
fi
check "bootstrapped set lints clean" 0 "OK" "$boot/docs/decisions"
if bash "$BOOTSTRAP" "$boot" > "$WORK/boot-second.log" 2>&1 && grep -q 'already exists' "$WORK/boot-second.log"; then
  ok "bootstrap is idempotent"
else
  bad "bootstrap is idempotent"
fi

# 9. bootstrap honours a custom directory.
custom="$WORK/custom"
mkdir -p "$custom"
bash "$BOOTSTRAP" "$custom" docs/adr > /dev/null 2>&1
if [ -f "$custom/docs/adr/README.md" ] && [ -f "$custom/docs/adr/0001-record-architecture-decisions.md" ]; then
  ok "bootstrap honours a custom directory"
else
  bad "bootstrap honours a custom directory"
fi

printf '\n%s passed, %s failed\n' "$PASS" "$FAIL"
if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
