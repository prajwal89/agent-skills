#!/usr/bin/env bash
# Fixture tests for the ADR, planning, and audit-output skills.
#
# Usage:
#   bash tests/run.sh
#
# Exit codes: 0 = all passed, 1 = at least one failure.
set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd)
LINT="$ROOT/skills/architecture-decision-records/scripts/adr-lint.sh"
BOOTSTRAP="$ROOT/skills/architecture-decision-records/scripts/bootstrap.sh"
PLAN_LINT="$ROOT/skills/planning/scripts/plan-lint.sh"
PLAN_LIST="$ROOT/skills/planning/scripts/plan-list.sh"
PLAN_BOOTSTRAP="$ROOT/skills/planning/scripts/bootstrap.sh"
AUDIT_LINT="$ROOT/skills/audit-output/scripts/audit-lint.sh"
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
    printf -- '- **Related:** src/example.js\n'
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

# write_plan <dir> <number> <slug> <title> <status> <ticked> <total>
write_plan() {
  local dir=$1
  local num=$2
  local slug=$3
  local title=$4
  local status=${5:-proposed}
  local ticked=${6:-0}
  local total=${7:-2}
  local folder="$dir/$num-$slug"
  local i
  mkdir -p "$folder"
  {
    printf -- '---\n'
    printf 'title: "%s"\n' "$title"
    printf 'description: "Example plan."\n'
    printf 'plan: "%s"\n' "$num"
    printf 'status: %s\n' "$status"
    printf 'created: 2026-01-01\n'
    printf 'updated: 2026-01-01\n'
    printf -- '---\n\n'
    printf '# %s\n\nOutcome.\n\n' "$title"
    printf '## At a glance\n\n| | |\n|---|---|\n| **Now** | Start |\n| **Next action** | Do it |\n| **Waiting on** | Nothing |\n| **Do not combine** | Nothing |\n| **Read first** | [01-phase.md](./01-phase.md) |\n\n'
    printf '## How to use this plan\n\nRead it.\n\n'
    printf '## Progress\n\n**%s of %s phases complete.** Last verified 2026-01-01.\n\n' "$ticked" "$total"
    i=0
    while [ "$i" -lt "$ticked" ]; do
      printf -- '- [x] Phase %s. Done\n' "$i"
      i=$((i + 1))
    done
    while [ "$i" -lt "$total" ]; do
      printf -- '- [ ] Phase %s. Open\n' "$i"
      i=$((i + 1))
    done
    printf '\n## Plan map\n\n| File | Contents |\n| --- | --- |\n| [01-phase.md](./01-phase.md) | Phase one |\n\n'
    printf '## Decisions locked\n\n- None.\n\n'
    printf '## Related\n\n- None.\n\n'
    printf '## Change log\n\n| Date | Change |\n| --- | --- |\n| 2026-01-01 | Plan created. |\n'
  } > "$folder/README.md"
  {
    printf '# 1. Phase one\n\n'
    printf -- '- **Parent plan:** [README.md](./README.md)\n'
    printf -- '- **Sections:** 1.1\n'
    printf -- '- **Does:** Do the work.\n'
    printf -- '- **Gate:** none\n\n---\n\n## 1.1 Task\n\n- [ ] Do it.\n'
  } > "$folder/01-phase.md"
}

# write_plan_index <dir> <row>...
write_plan_index() {
  local dir=$1
  shift
  local row
  {
    printf '# Implementation plans\n\n'
    printf '| Number | Plan | Status | Updated | Progress |\n'
    printf '| --- | --- | --- | --- | --- |\n'
    for row in "$@"; do
      printf '%s\n' "$row"
    done
  } > "$dir/README.md"
}

# check_plan <name> <expected exit> <expected text> <plans dir>
check_plan() {
  name=$1
  want=$2
  needle=$3
  dir=$4
  if out=$(bash "$PLAN_LINT" "$dir" 2>&1); then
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

# check_list <name> <expected exit> <expected text> <plans dir> [options]
check_list() {
  name=$1
  want=$2
  needle=$3
  dir=$4
  shift 4
  if out=$(bash "$PLAN_LIST" "$dir" "$@" 2>&1); then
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

# check_audit <name> <expected exit> <expected text> <audits dir>
check_audit() {
  name=$1
  want=$2
  needle=$3
  dir=$4
  if out=$(bash "$AUDIT_LINT" "$dir" 2>&1); then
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

# ADR fixtures.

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

# Planning fixtures.

# 10. A valid plan set passes.
plans="$WORK/plans"
mkdir -p "$plans"
write_plan "$plans" 000 example "Example plan" proposed 0 2
write_plan_index "$plans" "| [000](./000-example/README.md) | Example plan | proposed | 2026-01-01 | 0 of 2 phases |"
check_plan "valid plan set passes" 0 "OK" "$plans"

# 11. A plan with no registry row fails.
norow="$WORK/plans-norow"
mkdir -p "$norow"
write_plan "$norow" 000 example "Example plan"
write_plan_index "$norow"
check_plan "missing plan registry row fails" 1 "no registry row" "$norow"

# 12. A registry status that disagrees with the plan fails.
regstatus="$WORK/plans-regstatus"
mkdir -p "$regstatus"
write_plan "$regstatus" 000 example "Example plan" proposed 0 2
write_plan_index "$regstatus" "| [000](./000-example/README.md) | Example plan | active | 2026-01-01 | 0 of 2 phases |"
check_plan "plan registry status mismatch fails" 1 "does not match plan" "$regstatus"

# 13. A registry progress that disagrees with the plan fails.
regprogress="$WORK/plans-regprogress"
mkdir -p "$regprogress"
write_plan "$regprogress" 000 example "Example plan" proposed 0 2
write_plan_index "$regprogress" "| [000](./000-example/README.md) | Example plan | proposed | 2026-01-01 | 1 of 2 phases |"
check_plan "plan registry progress mismatch fails" 1 "registry progress" "$regprogress"

# 14. A chapter that is not linked from the README fails.
unlinked="$WORK/plans-unlinked"
mkdir -p "$unlinked"
write_plan "$unlinked" 000 example "Example plan"
printf '# 2. Extra\n\n- **Parent plan:** [README.md](./README.md)\n' > "$unlinked/000-example/02-extra.md"
write_plan_index "$unlinked" "| [000](./000-example/README.md) | Example plan | proposed | 2026-01-01 | 0 of 2 phases |"
check_plan "unlinked plan chapter fails" 1 "is not linked from the README" "$unlinked"

# 15. A proposed plan with a ticked phase fails.
ticked="$WORK/plans-ticked"
mkdir -p "$ticked"
write_plan "$ticked" 000 example "Example plan" proposed 1 2
write_plan_index "$ticked" "| [000](./000-example/README.md) | Example plan | proposed | 2026-01-01 | 1 of 2 phases |"
check_plan "proposed plan with ticked phase fails" 1 "use active" "$ticked"

# 16. A complete plan with an open phase fails.
plancomplete="$WORK/plans-complete"
mkdir -p "$plancomplete"
write_plan "$plancomplete" 000 example "Example plan" complete 1 2
write_plan_index "$plancomplete" "| [000](./000-example/README.md) | Example plan | complete | 2026-01-01 | 1 of 2 phases |"
check_plan "complete plan with open phase fails" 1 "status is complete" "$plancomplete"

# 17. A superseded plan without a successor fails.
plansuperseded="$WORK/plans-superseded"
mkdir -p "$plansuperseded"
write_plan "$plansuperseded" 000 example "Old plan" superseded 0 2
write_plan_index "$plansuperseded" "| [000](./000-example/README.md) | Old plan | superseded | 2026-01-01 | 0 of 2 phases |"
check_plan "superseded plan without successor fails" 1 "superseded_by is empty" "$plansuperseded"

# 18. A number gap warns but does not fail.
plangap="$WORK/plans-gap"
mkdir -p "$plangap"
write_plan "$plangap" 000 first "First plan"
write_plan "$plangap" 002 second "Second plan"
write_plan_index "$plangap" \
  "| [000](./000-first/README.md) | First plan | proposed | 2026-01-01 | 0 of 2 phases |" \
  "| [002](./002-second/README.md) | Second plan | proposed | 2026-01-01 | 0 of 2 phases |"
check_plan "plan number gap only warns" 0 "number gap" "$plangap"

# 19. A broken relative link warns but does not fail.
broken="$WORK/plans-broken"
mkdir -p "$broken"
write_plan "$broken" 000 example "Example plan"
printf '\n[missing](./missing.md)\n' >> "$broken/000-example/README.md"
write_plan_index "$broken" "| [000](./000-example/README.md) | Example plan | proposed | 2026-01-01 | 0 of 2 phases |"
check_plan "broken plan link only warns" 0 "broken relative link" "$broken"

# 20. bootstrap creates a plan registry and contract that lint clean, and is idempotent.
planboot="$WORK/planboot"
mkdir -p "$planboot"
if bash "$PLAN_BOOTSTRAP" "$planboot" > "$WORK/planboot-first.log" 2>&1; then
  ok "plan bootstrap runs"
else
  bad "plan bootstrap runs"
fi
if [ -f "$planboot/docs/plans/README.md" ] && [ -f "$planboot/docs/plans/AGENTS.md" ]; then
  ok "plan bootstrap creates the registry and contract"
else
  bad "plan bootstrap creates the registry and contract"
fi
check_plan "bootstrapped plan set lints clean" 0 "OK" "$planboot/docs/plans"
if bash "$PLAN_BOOTSTRAP" "$planboot" > "$WORK/planboot-second.log" 2>&1 && grep -q 'already exists' "$WORK/planboot-second.log"; then
  ok "plan bootstrap is idempotent"
else
  bad "plan bootstrap is idempotent"
fi

# 21. plan-list filters by status.
worklist="$WORK/plans-list"
mkdir -p "$worklist"
write_plan "$worklist" 000 active "Active plan" active 1 2
write_plan "$worklist" 001 proposed "Proposed plan" proposed 0 2
write_plan "$worklist" 002 complete "Complete plan" complete 2 2
write_plan_index "$worklist" \
  "| [000](./000-active/README.md) | Active plan | active | 2026-01-01 | 1 of 2 phases |" \
  "| [001](./001-proposed/README.md) | Proposed plan | proposed | 2026-01-01 | 0 of 2 phases |" \
  "| [002](./002-complete/README.md) | Complete plan | complete | 2026-01-01 | 2 of 2 phases |"
check_list "plan-list shows open plans" 0 "000-active" "$worklist"
if bash "$PLAN_LIST" "$worklist" | grep -qF "002-complete"; then
  bad "plan-list hides complete plans by default"
else
  ok "plan-list hides complete plans by default"
fi
check_list "plan-list filters by status" 0 "002-complete" "$worklist" --status=complete
check_list "plan-list filters by text" 0 "001-proposed" "$worklist" --all --grep=proposed

# Audit-output fixtures.

# 22. A valid audits tree passes.
audits="$WORK/audits"
mkdir -p "$audits/seo/2026-12-02_homepage-seo" "$audits/security/2026-12-02_auth-review"
printf '# Audits\n' > "$audits/README.md"
printf '# SEO audits\n' > "$audits/seo/README.md"
printf 'report\n' > "$audits/seo/2026-12-02_homepage-seo/REPORT.md"
printf 'report\n' > "$audits/security/2026-12-02_auth-review/REPORT.md"
check_audit "valid audits tree passes" 0 "OK" "$audits"

# 23. A legacy date-only run folder warns but does not fail.
legacy="$WORK/audits-legacy"
mkdir -p "$legacy/seo/2026-12-02"
printf '# Audits\n' > "$legacy/README.md"
printf 'report\n' > "$legacy/seo/2026-12-02/REPORT.md"
check_audit "legacy date-only run folder warns" 0 "legacy date-only" "$legacy"

# 24. A run folder with a non-kebab-case audit name fails.
badname="$WORK/audits-badname"
mkdir -p "$badname/seo/2026-12-02_Bad_Name"
printf '# Audits\n' > "$badname/README.md"
check_audit "non-kebab-case audit name fails" 1 "YYYY-MM-DD_{audit-name}" "$badname"

# 25. A non-date run folder fails.
baddate="$WORK/audits-baddate"
mkdir -p "$baddate/seo/run-1"
printf '# Audits\n' > "$baddate/README.md"
check_audit "non-date run folder fails" 1 "YYYY-MM-DD" "$baddate"

# 26. A stray sibling audit folder warns but does not fail.
strayroot="$WORK/stray"
mkdir -p "$strayroot/docs/audits/seo/2026-12-02_homepage-seo" "$strayroot/docs/code-audits/2026-11-14"
printf '# Audits\n' > "$strayroot/docs/audits/README.md"
printf 'report\n' > "$strayroot/docs/audits/seo/2026-12-02_homepage-seo/REPORT.md"
check_audit "stray audit folder warns" 0 "stray audit folder" "$strayroot/docs/audits"

printf '\n%s passed, %s failed\n' "$PASS" "$FAIL"
if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
