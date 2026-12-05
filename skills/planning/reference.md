# Planning reference

Supporting material for `SKILL.md`: full templates, a filled example, the front matter reference, the status model, the registry format, setup for a new project, the linter, an audit format, and worked examples from the reference implementation.

## Full plan README template

```markdown
---
title: "Short title"
description: "One sentence describing the outcome."
plan: "NNN"
status: proposed
created: YYYY-MM-DD
updated: YYYY-MM-DD
audience: "implementation agent (human or AI)"
scope:
  - "path/one"
related_plans: []
related_decisions: []
supersedes: []
superseded_by: null
tags: []
---

# Short title

One paragraph: what is true when this is done, and why it matters. If the plan replaces or depends on another plan, say so here. Three sentences at most.

## At a glance

| | |
|---|---|
| **Now** | Phase 0, pre-flight, not started |
| **Next action** | Collect the baseline evidence |
| **Waiting on** | Nothing |
| **Do not combine** | Phase 1 with phase 2 |
| **Read first** | [01-pre-flight.md](./01-pre-flight.md) |

## How to use this plan

1. Read this file, then the chapters in order.
2. Work phase by phase. Do not combine phases.
3. Read the linked ADRs before changing code.
4. Tick a box only after the listed verification passes.
5. This plan does not authorize a deploy. Ask the owner first.

## Progress

**0 of 3 phases complete.** Last verified YYYY-MM-DD.

- [ ] Phase 0. Pre-flight
- [ ] Phase 1. Implementation
- [ ] Phase 2. Verification and closeout

## Plan map

| File | Contents |
|---|---|
| [01-pre-flight.md](./01-pre-flight.md) | Scope, evidence, and the go/no-go decision |
| [02-implementation.md](./02-implementation.md) | Code changes and tests |
| [03-verification.md](./03-verification.md) | Acceptance checks, rollback, and closeout |

## Decisions locked

- The decision an executor must not reopen, and the reason it is locked.

## Decisions required

| # | Question | Recommendation | Owner |
|---|---|---|---|
| 1 | The open question | The recommended answer | project owner |

Delete this section when there are no open decisions.

## Open questions

- A question that does not block the current phase.

## Related

- [ADR 0000](../../decisions/0000-example.md)
- Sibling plan: [NNN-example](../NNN-example/README.md)
- Code: `path/to/file.php`, `path/to/test.php`

## Change log

| Date | Change |
|---|---|
| YYYY-MM-DD | Plan created. |
```

## Full chapter template

````markdown
# 1. Pre-flight

- **Parent plan:** [README.md](./README.md)
- **Sections:** 1.1 to 1.4
- **Does:** Describe the phase in one verb-first sentence.
- **Gate:** none
- **Status:** See the [plan index](./README.md).

---

## 1.1 Scope

Describe the boundary of this phase: what is in, what is out, and what the previous phase must have completed.

## 1.2 Tasks

- [ ] Task one, with one verifiable action.
- [ ] Task two.

## 1.3 Current configuration

**Pre-change capture:** `assets/pre-change-<surface>-YYYY-MM-DD.txt`, captured YYYY-MM-DD, secrets redacted. Restore: `<command or UI path>`. Omit this section when the phase changes nothing outside the repository.

## 1.4 Verification

```bash
vendor/bin/pest --filter=ExampleTest
```

Expected: the suite passes and the new behavior is covered.

**Rollback:** revert the phase commit. No data migration in this phase.

### Execution log

- YYYY-MM-DD: command, result, and any deviation.
````

## Filled example

A compact plan for a security rotation. It shows the shape, not a real repository.

```markdown
---
title: "Rotate the API signing key"
description: "Replace the legacy API signing key with a versioned key and remove the old one after the client migration window."
plan: "003"
status: proposed
created: 2026-02-01
updated: 2026-02-01
audience: "backend maintainer"
scope:
  - "config/api.php"
  - "app/Http/Middleware/VerifyApiSignature.php"
  - "tests/Feature/Api"
related_plans: []
related_decisions:
  - "docs/decisions/0012-api-signing-scheme.md"
tags:
  - security
  - api
  - rotation
---

# Rotate the API signing key

When this plan is done, the API accepts signatures from `v2` of the key, every active client has migrated, `v1` is rejected, and the old key is removed from the secret store.

## At a glance

| | |
|---|---|
| **Now** | Phase 0, inventory, not started |
| **Next action** | List every active client and its key version |
| **Waiting on** | Owner: approve the dual-verification window |
| **Do not combine** | Phase 3 with phase 2 |
| **Read first** | [01-inventory.md](./01-inventory.md), [ADR 0012](../../decisions/0012-api-signing-scheme.md) |

## How to use this plan

1. Read ADR 0012 before changing the verification middleware.
2. Phase 0 must pass before the new key is accepted in production.
3. Phase 1 and Phase 2 may overlap, but Phase 3 is a separate deploy after the client migration window.
4. This plan does not authorize a production deploy or a secret-store change. Ask the owner first.

## Progress

**0 of 4 phases complete.** Last verified 2026-02-01.

- [ ] Phase 0. Inventory and approval
- [ ] Phase 1. Dual verification
- [ ] Phase 2. Client migration
- [ ] Phase 3. Remove the old key

## Plan map

| File | Contents |
|---|---|
| [01-inventory.md](./01-inventory.md) | Client inventory, owner approval, rollback record |
| [02-dual-verification.md](./02-dual-verification.md) | Middleware change, tests, staging verification |
| [03-client-migration.md](./03-client-migration.md) | Client roster, migration window, monitoring |
| [04-remove-old-key.md](./04-remove-old-key.md) | Reject `v1`, delete the secret, final verification |

## Decisions locked

- Signatures use HMAC-SHA256 over the raw body and timestamp.
- The key id travels in the `X-Key-Id` header.
- `v1` stays accepted until every active client is on `v2`.
- The old key is deleted only after a 14 day window with no `v1` traffic.

## Related

- [ADR 0012. API signing scheme](../../decisions/0012-api-signing-scheme.md)
- Code: `app/Http/Middleware/VerifyApiSignature.php`, `tests/Feature/Api/SignatureTest.php`

## Change log

| Date | Change |
|---|---|
| 2026-02-01 | Plan created. |
```

## Front matter reference

### Required fields

| Field | Type | Rule |
| --- | --- | --- |
| `title` | string | Short title. Must match the README H1. |
| `description` | string | One sentence describing the outcome, not the activity. |
| `plan` | quoted string | Three-digit number matching the folder prefix. Quote it so YAML keeps leading zeros. |
| `status` | enum | One of `proposed`, `active`, `blocked`, `complete`, `superseded`, `abandoned`. |
| `created` | ISO date | `YYYY-MM-DD`. |
| `updated` | ISO date | `YYYY-MM-DD`. Update it whenever progress or scope changes. |

### Optional fields

| Field | Type | Rule |
| --- | --- | --- |
| `audience` | string | Who executes the plan. |
| `scope` | list of strings | Code paths, tables, or surfaces in scope. Paths may not exist yet. |
| `related_plans` | list of folder names | Sibling plans, without the `docs/plans/` prefix. |
| `related_decisions` | list of repo-relative paths | ADRs and other authoritative documents. |
| `supersedes` | list of folder names | Plans this one replaces. Mark the old ones `superseded`. |
| `superseded_by` | string or null | Folder name of the replacement plan. |
| `tags` | list of strings | Lowercase topics for search. |

## Status model

| Status | Meaning | Allowed edits |
| --- | --- | --- |
| `proposed` | Written and waiting for approval, a start date, or an owner. | Edit freely until work starts. |
| `active` | At least one phase has started, or an observation or rollback window is open. | Tick boxes, update progress, append change-log rows. |
| `blocked` | Waiting on a decision, approval, access, or an external dependency. | Record the blocker and the owner. |
| `complete` | Every phase is ticked and the final verification is recorded. | Add the outcome and follow-ups. Do not reopen; write a new plan. |
| `superseded` | Replaced by a newer plan. | Set `superseded_by`, add a note, keep every chapter. |
| `abandoned` | Deliberately stopped. | Record the reason and date in the change log. |

Use one value only. Do not write `active (mostly)` or `proposed/blocked`.

## Closing rules

- **Complete** only when every phase is ticked and the final verification is recorded. Add an outcome paragraph with the date, the deployed commit, and any follow-ups that were deliberately left out.
- **Superseded** when a newer plan replaces the remaining work. Set `superseded_by`, add a note at the top of the README, and keep every chapter.
- **Abandoned** when the work is deliberately dropped. Record the reason and the date in the change log.
- Never delete a plan folder. It is the record of what was tried.
- Do not renumber. A new plan always takes the next free number, even if it replaces an old one.

## Registry format

The registry is a table in `docs/plans/README.md`:

```markdown
| Number | Plan | Status | Updated | Progress |
| --- | --- | --- | --- | --- |
| [000](./000-traffic-recovery-plan/README.md) | Traffic recovery | active | 2026-11-23 | 0 of 5 phases |
| [001](./001-mcp-server-and-analytics/README.md) | MCP server and analytics | proposed | 2026-11-23 | 0 of 9 phases |
```

Rules:

- The link text is the three-digit number.
- The link target is `./<folder>/README.md`.
- The status, updated date, and progress match the plan README exactly.
- The table is in ascending number order.
- Update the row in the same edit as the plan status or progress change.

The linter compares the three values separately, because a working link alone does not prove the row is accurate.

## Bootstrap a new project

### Option 1: the script

```bash
cd your-project
bash .agents/skills/planning/scripts/bootstrap.sh . docs/plans
```

It creates `docs/plans/README.md` (the registry) and `docs/plans/AGENTS.md` (the project contract). Both files are skipped if they already exist. A custom directory such as `docs/work/plans` works too.

### Option 2: by hand

1. Create `docs/plans/` and `docs/plans/README.md` with the registry table above.
2. Add `docs/plans/AGENTS.md` with the hard rules from `SKILL.md`: numbering, folder layout, front matter, README sections, progress evidence, append-only history, safety, secrets, copy rules, and registry sync. Keep it short enough to read before editing a plan.
3. Write the first plan with the full README and chapter templates above. Start at `000`, or at `001` if the project reserves `000`.
4. Point contributors at the plan directory in `AGENTS.md`, `CONTRIBUTING.md`, or the project's rule files:

```markdown
- Before a multi-step change, read `docs/plans/`. Write a plan when the work spans more than one file, deploy, or approval gate. Tick a box only after its verification passes. Keep the registry row in sync.
```

5. Decide who approves. A plan that needs an approval gate must say who grants it and what approval covers. Approval for the plan is not approval for a production deploy, a destructive change, or spending.

## Plan scripts

### Check

```bash
bash .agents/skills/planning/scripts/plan-lint.sh docs/plans
```

Exit codes:

- `0`: no structural errors. Warnings may exist.
- `1`: at least one structural error.

Checks:

- Plan folders match `NNN-kebab-case-title/`; numbers are unique; gaps are warnings.
- Every folder has a `README.md` with front matter.
- Required front matter fields exist; `plan` matches the folder prefix; `title` matches the H1; status and dates are valid.
- `superseded_by` points to an existing folder when the plan is superseded.
- Required README sections exist: `## Progress`, `## Plan map`, `## Change log`.
- `## At a glance`, `## How to use this plan`, `## Related`, and `## Decisions locked` or `## Decisions required` are warned about when missing.
- The progress summary matches the number of ticked phase boxes.
- A `complete` plan has every phase ticked.
- Every chapter file is linked from the README, and every chapter link resolves.
- Every plan folder has a registry row; every registry row has a folder; the row number, status, updated date, and progress match the plan.
- Broken relative links in README and chapter files are warnings.
- Related plans and related decision paths are checked when they are simple list entries.

Limitations:

- It does not judge whether the plan is good, achievable, or still true.
- It does not execute the verification commands.
- It does not parse arbitrary YAML. It handles the scalar fields and simple list entries in this template.
- It assumes one flat directory, three-digit numbers, and a `README.md` registry.

### List

```bash
bash .agents/skills/planning/scripts/plan-list.sh docs/plans
bash .agents/skills/planning/scripts/plan-list.sh docs/plans --status=proposed --stale=30
bash .agents/skills/planning/scripts/plan-list.sh docs/plans --tag=security --grep=key
```

The default filter is `active,blocked,proposed`. Pass `--all` to include complete, superseded, and abandoned plans. The output orders active work first, then blocked, then proposed.

### Bootstrap

```bash
bash .agents/skills/planning/scripts/bootstrap.sh . docs/plans
```

Idempotent. It never overwrites an existing registry or contract.

## Audit report format

Report findings by severity so the reader can fix the dangerous ones first.

```markdown
| Severity | Location | Finding | Action |
| --- | --- | --- | --- |
| High | `docs/plans/README.md:11` | Plan 004 is `active` and `2 of 7`; the plan README is `complete` and `7 of 7` | Update the registry row |
| Medium | `016-.../README.md:90` | Link to a removed ADR filename | Point to the current ADR |
| Low | `010-.../README.md:54` | Phase 5 is open while implementation is done | Keep it open until the observation window closes |
```

Rules for the audit:

- Structural defects such as registry rows, link labels, broken links, progress counts, and typos can be fixed in place.
- A plan that no longer matches reality is not a typo. Supersede it or mark it blocked, and record why.
- A `complete` plan with open boxes is a high-severity finding. Either the boxes are stale or the status is wrong.
- An `active` plan with no update in a long time is a finding. Check whether it is actually blocked, abandoned, or still owned.
- Do not rewrite a change-log row or delete a chapter to make the history look cleaner.

## Worked examples from the reference implementation

The defaults in this skill come from a production repository with more than 20 plans. These are the patterns worth copying, and the defects worth catching.

### Registry drift is the most common failure

Plan 004 was complete in its own README: status `complete`, 7 of 7 phases, updated 2026-11-25. The registry still said `active`, 2 of 7 phases, updated 2026-11-23. The plan was right and the index was stale. A reader who trusted the registry would think the work was still running.

Lesson: the registry is part of the plan. Update it in the same edit as the status or progress. The linter compares status, date, and progress separately because a working link alone does not prove the row is accurate.

### Broken links hide in front matter and Related sections

Plan 016 linked to `0007-cache-ttl-and-invalidation.md` and `0029-public-pages-server-rendered.md`, but the current ADRs were `0007-cache-ttl-policy.md` and `0029-public-pages-without-livewire.md`. The same stale names appeared in `related_decisions` and in the Related section.

Lesson: check both the prose links and the front matter paths. A plan that cites a renamed ADR sends the next reader to a 404.

### A phase stays open while its verification window is open

Plan 010 had implemented phase 5 and passed the acceptance matrix, but the phase box stayed open for a 7 day observation window. The progress line said so, and the change log recorded the restart after the cache tier was turned off.

Lesson: implementation done is not phase done when the phase includes an observation or rollback window. Keep the box open and name the window.

### Legacy ticks need a note

Plan 006 was migrated from a single-file plan. Several chapter boxes were never reconciled, but the phase boxes were ticked from the plan's status and later ADRs. The README carries a `**Legacy note:**` explaining that the phase boxes are the sign-off and the chapter boxes are original planning detail.

Lesson: do not silently tick stale boxes. If a migration makes the chapter detail and the phase sign-off disagree, record the gap.

### A proposed plan can name its open decisions

Plan 012 was written before the owner had answered two product questions. It used `## Decisions required` with a question, a recommendation, and an owner for each. The rest of the plan stayed executable.

Lesson: a plan does not need every decision resolved to be useful. It needs the open ones visible and owned.

### Superseding keeps the research

Plan 005 planned two pages in one rendering stack. Plan 012 reversed that decision, kept the URL architecture and redirect matrix, and marked 005 `superseded` with `superseded_by`. The old folder remains as research.

Lesson: supersede, do not delete. The old plan explains why the first approach was chosen.

### Abandoning is a decision, not a silent stop

Plan 002 was marked `abandoned` when the remaining cleanup phases were no longer needed. The change log records the reason: the dead code and dormant subsystems were accepted as-is.

Lesson: an abandoned plan is still history. Record the reason and date so a future reader does not restart it by mistake.

### The change log records plan changes, not commits

Plan 010's change log records the CDN rule changes, a plan limitation, the incident that led to an ADR, and the decision to keep the cache rules. It does not list every commit.

Lesson: the change log is for scope, decisions, incidents, and status. The commit history already has the commits.

### Closing needs an outcome and follow-ups

Plan 006 closed with the deployed commit SHAs, the date, and the work deliberately left to plan 008. A reader can tell what shipped and what did not.

Lesson: a completed plan without an outcome and follow-ups is only a checked list.

## Review checklist

Before merging a new or changed plan:

- [ ] Is a plan the right artifact, not an ADR, a rule, or a task list?
- [ ] Is the outcome a state, not an activity?
- [ ] Does every phase have a verifiable task and a verification line?
- [ ] Are the risky phases paired with a rollback?
- [ ] Are the locked decisions explicit, and are the open decisions owned?
- [ ] Is the progress count equal to the ticked boxes?
- [ ] Does every tick have a command, result, and date?
- [ ] Is the status honest?
- [ ] Does the registry row match the plan?
- [ ] Do all links resolve, including front matter paths?
- [ ] Is the README still an index, not the whole plan?
- [ ] Does `## At a glance` name a next action and a waiting-on value?
- [ ] Is anything secret, personal, or production-specific in the plan?
- [ ] Does the plan avoid authorizing a deploy, a destructive change, or spending?
- [ ] Does it follow the project's copy rules?
- [ ] Is the number new and unused?
