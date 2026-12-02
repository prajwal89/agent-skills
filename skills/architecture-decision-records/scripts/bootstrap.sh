#!/usr/bin/env bash
# bootstrap.sh
# Create the ADR directory and index in a project, plus a first record that
# says the project keeps ADRs at all.
#
# Usage:
#   bash bootstrap.sh [TARGET_DIR] [ADR_DIR]
#   bash bootstrap.sh . docs/decisions
#   bash bootstrap.sh . docs/adr
#
# Idempotent: existing files are skipped, never overwritten.
# Exit codes: 0 = ready, 1 = bad arguments.
set -eu

TARGET="${1:-.}"
ADR_DIR="${2:-docs/decisions}"

if [ ! -d "$TARGET" ]; then
  printf 'error: target directory not found: %s\n' "$TARGET" >&2
  exit 1
fi

DIR="$TARGET/$ADR_DIR"
INDEX="$DIR/README.md"
FIRST="$DIR/0001-record-architecture-decisions.md"
TODAY=$(date +%Y-%m-%d)

mkdir -p "$DIR"

if [ -f "$INDEX" ]; then
  printf 'skip: %s already exists\n' "$INDEX"
else
  cat > "$INDEX" <<'EOF'
# Architecture decision records

Short records for choices that would otherwise look surprising in the code. Read the relevant record before "cleaning up" an intentional pattern. Update the record when the decision changes.

| ADR | Decision | Status |
| --- | --- | --- |
| [0001](0001-record-architecture-decisions.md) | Record architecture decisions | Accepted |

## Template

```markdown
# NNNN. Title

- **Status:** Proposed | Accepted | Superseded by ADR-XXXX | Deprecated
- **Date:** YYYY-MM-DD
- **Related:** code paths, tests, rules, plans, audits, issues, prior ADRs

## Context

What forces are at play? What makes the obvious choice wrong?

## Decision

What we will do, and what we will not do.

## Consequences

What becomes easier, what becomes harder, and what must be revisited.
```

Statuses: `Accepted` means follow it now. `Accepted (temporary)` means follow it but a dated removal plan exists. Do not silently change an accepted ADR. Add a new one and mark the old one superseded.
EOF
  printf 'created %s\n' "$INDEX"
fi

if [ -f "$FIRST" ]; then
  printf 'skip: %s already exists\n' "$FIRST"
else
  cat > "$FIRST" <<EOF
# 0001. Record architecture decisions

- **Status:** Accepted
- **Date:** $TODAY
- **Related:** \`$ADR_DIR/README.md\`

## Context

Choices that look surprising in the code are re-litigated or silently reversed when the reason is not written down. Commit messages and plans are not durable enough: plans close, and commits are hard to find.

## Decision

- Record every decision that would surprise a future reader in \`$ADR_DIR/\`, one record per decision.
- Number records sequentially and never reuse a number.
- Keep accepted records append-only. Supersede them with a new record.
- Link each record from the rule, plan, code comment, or test that depends on it.

## Consequences

- The project gains a small, durable decision log.
- Every surprising pattern has a place to explain itself.
- Writing the record takes time, and a record without evidence is worse than no record.
EOF
  printf 'created %s\n' "$FIRST"
fi

printf '\nnext:\n'
printf '  1. Point contributors at %s/README.md in AGENTS.md or CONTRIBUTING.md.\n' "$ADR_DIR"
printf '  2. Run the checker: bash .agents/skills/architecture-decision-records/scripts/adr-lint.sh %s\n' "$ADR_DIR"
