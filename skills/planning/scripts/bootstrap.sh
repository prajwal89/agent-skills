#!/usr/bin/env bash
# bootstrap.sh
# Create the plans directory, its registry, and a short project contract.
#
# Usage:
#   bash bootstrap.sh [TARGET_DIR] [PLANS_DIR]
#   bash bootstrap.sh . docs/plans
#   bash bootstrap.sh . docs/work/plans
#
# Idempotent: existing files are skipped, never overwritten.
# Exit codes: 0 = ready, 1 = bad arguments.
set -eu

TARGET="${1:-.}"
PLANS_DIR="${2:-docs/plans}"

if [ ! -d "$TARGET" ]; then
  printf 'error: target directory not found: %s\n' "$TARGET" >&2
  exit 1
fi

DIR="$TARGET/$PLANS_DIR"
REGISTRY="$DIR/README.md"
CONTRACT="$DIR/AGENTS.md"

mkdir -p "$DIR"

if [ -f "$REGISTRY" ]; then
  printf 'skip: %s already exists\n' "$REGISTRY"
else
  cat > "$REGISTRY" <<'EOF'
# Implementation plans

Every implementation plan lives in its own numbered folder. The folder `README.md` is the index and progress tracker; the numbered chapters hold the detail. The rules for creating and updating a plan are in [`AGENTS.md`](./AGENTS.md).

## Plan registry

| Number | Plan | Status | Updated | Progress |
| --- | --- | --- | --- | --- |

## Creating a new plan

1. Read `AGENTS.md`.
2. Find the next free number.
3. Create `NNN-kebab-case-title/` with a `README.md` and the chapter files.
4. Add the plan to the registry above.
5. Update cross-references in ADRs, audits, and sibling plans.
EOF
  printf 'created %s\n' "$REGISTRY"
fi

if [ -f "$CONTRACT" ]; then
  printf 'skip: %s already exists\n' "$CONTRACT"
else
  cat > "$CONTRACT" <<'EOF'
# Plans directory conventions

This directory holds every implementation plan for the project. This file is the contract for creating, updating, and closing a plan. Read it before writing or editing anything under this directory.

## Hard rules

1. **One plan is one folder:** `NNN-kebab-case-title/`.
2. **`NNN` is a three-digit sequence starting at `000`.** A new plan takes the next free number. Never reuse, renumber, or delete a number, even after a plan is closed.
3. **Every plan folder has a `README.md`.** It is the index: YAML front matter, outcome, at-a-glance table, progress, plan map, decisions, change log, and related links.
4. **Split the plan body into numbered chapters** (`01-goal.md`, `02-schema.md`, and so on). Keep section numbers stable so references such as "section 4.3" stay valid after a file move.
5. **Progress uses GitHub task-list checkboxes.** Tick `- [ ]` to `- [x]` only after the stated verification passes. Record the evidence on the tick line.
6. **A plan folder is append-only history.** Never delete a plan, renumber a folder or section, or rewrite a change-log row. Mark it `complete`, `superseded`, or `abandoned` and keep the files. Only `status`, `updated`, `## Progress`, and the registry row may be edited in place.
7. **Plans describe work; they do not authorize it.** Deployment, destructive data changes, spending, and production windows still need explicit approval.
8. **Never store secrets, credentials, customer data, or private keys** in a plan. Reference the secret store instead.
9. **Follow the project's copy rules.** If it bans em dashes and en dashes, use a comma, colon, or full stop instead.
10. **Keep the registry in sync.** Add or update the plan's row in `README.md` whenever a plan is created or its status or progress changes.
11. **Capture external configuration before changing it.** A phase that edits DNS, CDN, server, cron, or production environment settings outside the repository records the current working values under the plan's `assets/` (or inline in the chapter), dated and with secrets redacted, and states how to restore them. A phase without that capture stays open.

## Folder layout

```text
docs/plans/
├── AGENTS.md                 # this contract
├── README.md                 # registry of every plan
└── NNN-kebab-case-title/
    ├── README.md             # required index and progress tracker
    ├── 01-....md             # chapter, in execution order
    ├── 02-....md
    └── assets/               # optional images, diagrams, source data
```

- Chapter files use two-digit order prefixes (`01`, `02`, ...). Add a new chapter at the end; do not renumber existing chapters.
- A plan that fits in a single short document may keep its body in `README.md`. Once it has more than about three phases, split it into chapters.
- Put source data, CSVs, and images in `assets/`. Do not scatter them between chapters.
- Do not nest plan folders. A sub-plan is a chapter of its parent plan unless it is independent enough to own a number.

## README contract

A plan `README.md` contains these sections, in this order. Omit a section only when it would be empty.

1. **H1 title.** Matches `title` in the front matter.
2. **Outcome.** One short paragraph: what is true when the plan is done, and why it matters. Three sentences at most.
3. **`## At a glance`.** A five-row table that answers the 30 second test: where we are, the next action, what is blocked, what must not be combined, and what to read first.
4. **`## How to use this plan`.** Reading order, approval gates, what must not be combined, and any access requirements.
5. **`## Progress`.** A summary line plus one checkbox per phase.
6. **`## Plan map`.** A table mapping each chapter to its contents.
7. **`## Decisions locked`.** The choices an executor must not reopen. Use `## Decisions required` when a decision is still open, and name who must answer it.
8. **`## Open questions`.** Optional, non-blocking questions.
9. **`## Related`.** Links to ADRs, sibling plans, and the main code paths.
10. **`## Change log`.** Newest first. Date and the change, not every commit.

## Chapter contract

Each chapter is a standalone, ordered part of the plan. It must be readable by an agent that has not read the other chapters.

- The H1 names the chapter and its section range.
- The header block carries `**Parent plan:**`, `**Sections:**`, `**Does:**`, and `**Gate:**`. `Does` is one verb-first sentence. `Gate` is `none`, `owner approval`, `deploy approval`, or the named prerequisite.
- Every actionable item is a checkbox with one verifiable action.
- Every phase ends with a `**Verification:**` line naming the exact command or manual check, a `**Rollback:**` note when it changes production, and a `**Pre-change capture:**` line when it changes settings outside the repository.
- Keep section numbers stable. Add `2.5` instead of renumbering `2.1` to `2.4`.

## Executing a plan

1. Read the README, then the chapters in order. Read the linked ADRs before editing code.
2. Check `status` and `## Progress`. Do not start a phase whose prerequisite is open.
3. Work one phase at a time. Do not combine a cutover phase with cleanup, and do not bundle an approval gate with the work it gates.
4. Run the chapter's verification. If it fails, leave the phase open and record the failure.
5. Tick the chapter boxes and the README phase box in the same commit. Put the evidence on the tick line.
6. Update `updated` in the front matter and append a change-log row when scope, decisions, or status change.
7. If the work reveals a durable project convention, write it into `AGENTS.md` or the project's rule files in the same change.

## Closing or replacing a plan

- Mark `complete` only when every phase is ticked and the final verification is recorded. Add an outcome paragraph with the date, the deployed commit, and any follow-ups that were deliberately left out.
- Mark `superseded` when a newer plan replaces the remaining work. Set `superseded_by`, add a note at the top of the README, and keep every chapter.
- Mark `abandoned` when the work is deliberately dropped. Record the reason and the date in the change log.
- Never delete a plan folder. It is the record of what was tried.
- Do not renumber. A new plan always takes the next free number, even if it replaces an old one.

## Validating a plan

Run the structural linter before committing a plan change, for example:

```bash
bash .agents/skills/planning/scripts/plan-lint.sh docs/plans
```

It checks numbering, front matter, progress counts, chapter links, registry parity, and broken relative links. It does not judge whether the plan is good.
EOF
  printf 'created %s\n' "$CONTRACT"
fi

printf '\nnext:\n'
printf '  1. Point contributors at %s/AGENTS.md in the project instructions.\n' "$PLANS_DIR"
printf '  2. Add the first plan: %s/000-<slug>/README.md plus its chapters.\n' "$PLANS_DIR"
printf '  3. Add the registry row, then run: bash .agents/skills/planning/scripts/plan-lint.sh %s\n' "$PLANS_DIR"
