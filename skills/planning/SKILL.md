---
name: planning
description: "Creates, maintains, executes, and audits skimmable implementation plans stored as numbered folders with a README, YAML front matter, and chapter files. Use when asked to create or write a plan, roadmap, phased implementation, migration plan, runbook, or progress tracker; when work spans multiple files, deploys, or approval gates; when updating plan status or ticking checkboxes; when moving a legacy single-file plan into the numbered structure; when a plan is hard to scan or needs an at-a-glance summary; or when setting up a plan system in a new project. Covers numbering, progress evidence, append-only history, the registry, external configuration capture, and review."
---

# Planning

A plan is durable, executable work with phases, evidence, and a rollback. It is not a chat answer, a design document, or a promise.

The project's own plan contract is the authority. If `docs/plans/AGENTS.md` exists, read it first and follow it. This skill is the portable workflow. The defaults below are for a project that has no plan system yet.

## Before you write: find the existing convention

Inspect the repository before drafting anything. Look for a plans directory, project instructions, and existing plans: `docs/plans/`, `docs/work/plans/`, a plan registry, or a planning tool. An established convention overrides the defaults below.

Match:

- **Location and numbering:** the existing directory, the number of digits, and the starting number. Continue the sequence. Do not restart at `000`, and do not introduce a second scheme.
- **Folder and chapter names:** keep the existing slug style and chapter prefixes.
- **Front matter:** reuse the project's fields and status vocabulary instead of the template's.
- **Registry:** copy its columns and row format. Do not add a second index.
- **Copy rules:** follow the project's ban on dashes, casing, or terminology.

If the evidence conflicts, with two plan directories or a registry that does not match the folders, surface the conflict instead of adding a third convention. Apply the defaults only when no convention can be established, and record that choice.

## Project profile

Fill this once per repository. If plans already exist, copy their conventions instead of these defaults.

| Setting | Default | Notes |
| --- | --- | --- |
| Directory | `docs/plans/` | One folder per plan. Do not nest plan folders. |
| Registry | `docs/plans/README.md` | A table of every plan with number, title, status, updated date, and progress. |
| Plan folder | `NNN-kebab-case-title/` | Three digits, starting at `000`. Never reused. |
| Folder README | `README.md` | Required. Front matter, outcome, at-a-glance table, progress, plan map, decisions, related links, change log. |
| Chapters | `NN-kebab-case-title.md` | Two-digit order prefix. One phase per chapter where practical. |
| Front matter | `title`, `description`, `plan`, `status`, `created`, `updated` | Optional: `audience`, `scope`, `related_plans`, `related_decisions`, `supersedes`, `superseded_by`, `tags`. |
| Statuses | `proposed`, `active`, `blocked`, `complete`, `superseded`, `abandoned` | One value only. No qualifiers such as `active (mostly)`. |
| Progress | `**N of M phases complete.**` plus one `- [ ] Phase` checkbox per phase | The checkbox is the phase sign-off. |
| Evidence | Command, result, date on the tick line | "Verified" without evidence is not a tick. |
| History | Append-only | Only `status`, `updated`, `## Progress`, and the registry row change in place. |

Full templates, a worked example, bootstrap steps, and the audit format are in `reference.md`. The scripts are `scripts/plan-lint.sh`, `scripts/plan-list.sh`, and `scripts/bootstrap.sh`.

## When a plan is needed

Write one when the work:

- spans more than one file, layer, deploy, or maintenance window;
- has a production cutover, data migration, rollback, or approval gate;
- changes settings that live outside the repository, such as DNS, a CDN, a server, or production environment keys;
- needs decisions from the owner before code can start;
- will be executed by someone who does not have this conversation in context;
- is risky enough that a future reader must know what was checked and what was deliberately skipped;
- has phases that must be verified and signed off independently.

Do not write one for:

- a one-file fix, a copy change, or a task that fits in a commit message;
- a single decision, which belongs in an ADR;
- a style rule or convention, which belongs in the project's rule files;
- a task list for one session, which belongs in the issue tracker or the conversation;
- a design document with no execution steps.

Keep the artifacts separate:

| Artifact | Answers | Lifetime |
| --- | --- | --- |
| Plan | How and when, with evidence | Until complete, superseded, or abandoned |
| ADR | Why this choice, and what it costs | Durable, append-only |
| Rule | What to do in this path | Durable until changed |
| Glossary | What we call it | Durable |

## The contract

1. **One plan is one numbered folder.** Numbers are permanent. Never reuse, renumber, or delete one.
2. **Every folder has a README.** It is the index and progress tracker, not an optional introduction.
3. **Split the body into numbered chapters.** Keep section numbers stable so "section 4.3" stays valid after a move.
4. **Every actionable item is a checkbox.** One verifiable action per box. Tick only after verification.
5. **Put evidence on the tick line.** Name the command, the result, and the date. "Verified" alone is not evidence.
6. **A plan folder is append-only history.** Never delete a plan, renumber a folder or section, or rewrite a change-log row. Only `status`, `updated`, `## Progress`, and the registry row change in place; change-log rows are appended. Mark it `complete`, `superseded`, or `abandoned` and keep the files.
7. **A plan describes work; it does not authorize it.** Deployment, destructive data changes, spending, and production windows still need explicit approval.
8. **Never store secrets, credentials, customer data, or private keys.** Reference the secret store instead.
9. **Keep the registry in sync.** Add or update the plan's row whenever the plan is created or its status or progress changes.
10. **Write the plan before the work and update it with the work.** A plan written after the fact is a report, not a plan.
11. **Capture external configuration before changing it.** A phase that edits DNS, a CDN, a server, cron, or production environment keys records the current working values, dated and with secrets redacted, and states how to restore them.

## Write for the skim

Readers skim first and read second, even when they open every file. Write for the skim pass, then keep the detail correct for the read pass. This applies to new plans and new chapters; do not restructure a historical plan just to add the table.

### The 30 second test

Someone who opens only the README must answer these without scrolling past the first two screens:

1. What is true when this is done?
2. Where are we now, and what is the next action?
3. Is anything blocked, and who must answer?
4. What must not be started or combined yet?

If an answer takes searching, restructure the plan. Do not bolt a summary onto the same wall of text.

### Rules

- **Front-load every section.** State the conclusion in the first line under the heading. A reader who stops after one sentence must not be misled.
- **One idea per paragraph, three sentences at most.** Split the paragraph instead of compressing it.
- **Tables for state, prose for reasons.** Phases, decisions, options, and current configuration are tables. Prose carries only the why.
- **Bold lead-ins on bullets.** `- **Rollback:** drop the columns.` reads faster than a sentence whose point arrives last.
- **Verb-first task lines.** One action per checkbox, about 15 words or fewer. Put the reason in a sentence above the list.
- **Name the depth level.** Research, measurements, and history sit after the action or in `assets/`, prefixed `Reference:` so a skimmer can skip them without missing a task.
- **Give gates and blockers their own line.** `**Gate:** owner approval`, `**Blocked:** waiting on DNS access`, and `**Pre-change capture:** ...` never hide inside a paragraph.
- **Repeat the four answers, not the detail.** The current phase and next action appear in the README and in the chapter. Never repeat commands, numbers, or status, which drift.
- **Keep nesting shallow.** Two list levels and four prose lines are the ceiling.
- **Follow the project's copy rules.** If it bans em dashes and en dashes, use a comma, colon, or full stop.

## Create a plan

### 1. Check for an existing plan

```bash
grep -rnE "<topic>|<path>|<owner>" docs/plans
```

Read the registry and every matching plan. Read the linked ADRs before changing code. If a plan exists and is still valid, update it. If it is superseded, create a new plan and mark the old one `superseded`.

### 2. Allocate the number

```bash
find docs/plans -maxdepth 1 -type d -name '[0-9][0-9][0-9]-*' -printf '%f\n' | sort | tail -1
```

Take the next number. If the highest is `008-retire-qdrant-use-pgvector`, create `009-<slug>`. If nothing prints, start at `000`. Numbers are permanent. If a gap exists, leave it; do not fill a gap and do not renumber to make the sequence tidy.

### 3. Choose the shape

- **A small change is one phase.** Keep it in `README.md` with its tasks and verification. Do not split it into pre-flight, implementation, and verification phases, or invent phases to look thorough.
- Add a phase only for a real boundary: its own approval gate, deploy or rollback window, data migration, verification step, or external configuration change.
- A short plan with one or two phases can live in `README.md`.
- A plan with more than about three phases gets one chapter per phase: `01-pre-flight.md`, `02-schema.md`, `03-write-path.md`, and so on.
- Put research data, CSVs, and images in `assets/` or a named data folder, not between chapters.
- A dependent sub-plan is a chapter of the parent plan. Only an independent plan gets its own number.

### 4. Write the README

Start with front matter. Required fields: `title`, `description`, `plan`, `status`, `created`, `updated`. Add `audience`, `scope`, `related_plans`, `related_decisions`, `supersedes`, `superseded_by`, and `tags` when they help.

```yaml
---
title: "Short title"
description: "One sentence describing the outcome."
plan: "009"
status: proposed
created: 2026-11-23
updated: 2026-11-23
audience: "implementation agent (human or AI)"
scope:
  - "path/one"
related_plans: []
related_decisions: []
tags: []
---
```

Then add, in order:

1. H1 matching `title`.
2. One short paragraph: what is true when the plan is done, three sentences at most.
3. `## At a glance`: the five-row table below, so the first screen passes the 30 second test.
4. `## How to use this plan`: reading order, approval gates, what must not be combined.
5. `## Progress`: `**0 of N phases complete.**` plus one checkbox per phase.
6. `## Plan map`: a table mapping each chapter to its contents.
7. `## Decisions locked` or `## Decisions required`.
8. `## Open questions` when needed.
9. `## Related`: ADRs, sibling plans, code paths.
10. `## Change log`: newest first.

```markdown
## At a glance

| | |
|---|---|
| **Now** | Phase 2, write path, not started |
| **Next action** | Add the vector columns in one migration |
| **Waiting on** | Owner: choose persistent PDO or pgBouncer (chapter 02) |
| **Do not combine** | Phase 5 cutover with phase 6 cleanup |
| **Read first** | [02-options.md](./02-options.md), [ADR 0027](../../decisions/0027-embeddings-on-model-tables.md) |
```

Update it in the same edit as `## Progress`. It summarises the plan; it does not track it, so `## Progress` wins when the two disagree.

### 5. Write the chapters

Each chapter gets an H1, a parent-plan link, the section range, a `Does:` line, a `Gate:` line, and then the tasks. Every actionable item is a checkbox. Every phase ends with a verification line naming the exact command or check, a rollback note when it changes production, and a pre-change capture when it changes settings outside the repository.

```markdown
# 2. Schema

- **Parent plan:** [README.md](./README.md)
- **Sections:** 2.1 to 2.4
- **Does:** Add the vector columns and their indexes.
- **Gate:** none
- **Status:** See the [plan index](./README.md).

---

## 2.1 Migration

- [ ] Add the vector columns in one migration.
- [ ] Verify: `php artisan migrate:fresh` passes on PostgreSQL and SQLite.

**Rollback:** drop the columns in `down()`. No data is backfilled in this phase.
```

`Does` is one verb-first sentence so a skimmer can decide to skip the chapter. `Gate` is `none`, `owner approval`, `deploy approval`, or the named prerequisite. Keep both in the header block, never in the body.

Keep section numbers stable. Add `2.5` instead of renumbering `2.1` to `2.4`.

### 6. Register the plan

Add a row to `docs/plans/README.md`:

```markdown
| [009](./009-short-slug/README.md) | Short title | proposed | 2026-11-23 | 0 of 4 phases |
```

The row must match the front matter and the progress summary. When status or progress changes, update the row in the same edit.

### 7. Update cross-references

Search for the old path if a plan moved, and update ADRs, audits, tests, docs, and sibling plans:

```bash
rg -n "plans/<old-slug>|plans/<old-file>\.md" --glob '!vendor' --glob '!node_modules' --glob '!storage'
```

### 8. Validate

Run the structural linter first (see [Validate and find plans](#validate-and-find-plans)), then these manual checks:

- [ ] Front matter is valid YAML and `plan` matches the folder prefix.
- [ ] The H1 matches `title`.
- [ ] Every chapter appears in the plan map.
- [ ] Every relative link resolves.
- [ ] The progress count matches the ticked boxes.
- [ ] `## At a glance` matches `## Progress` and names a next action and a waiting-on value.
- [ ] The skim pass works: headings, first lines, bold leads, tables, and boxes carry the outcome, current phase, next action, and blockers.
- [ ] Every tick has evidence: command, result, date.
- [ ] The registry row matches the front matter.
- [ ] No secrets, tokens, or customer data.
- [ ] The project's copy rules are followed.

## Validate and find plans

Three dependency-free scripts live in the skill folder. They run from any directory and need no framework boot.

```bash
# Choose work: open plans, with progress and the next open phase.
bash .agents/skills/planning/scripts/plan-list.sh

# Narrow by status, tag, age, or text.
bash .agents/skills/planning/scripts/plan-list.sh --status=proposed --stale=30
bash .agents/skills/planning/scripts/plan-list.sh --tag=seo --grep=cache

# Validate before closing or committing a plan change.
bash .agents/skills/planning/scripts/plan-lint.sh docs/plans
```

`plan-list.sh` defaults to `active`, `blocked`, and `proposed`; pass `--all` or `--status=complete` to widen it. `plan-lint.sh` exits non-zero on structural errors and warns on drift, including a `proposed` plan with ticked phases, an `active` plan with none, and an `active` plan untouched for 30 days. Run it before committing a plan change.

`bootstrap.sh` creates the plans directory, an empty registry, and a project contract. It is idempotent and skips files that already exist. Use it when a project has no plan system yet.

## Capture the last working configuration

Before a phase changes settings that live outside the repository, record the values that currently work. There is no git history for DNS, a CDN, Nginx, a process manager, or a server cron file, so the capture is the only way back.

This applies to:

- **DNS and CDN zones:** records, proxy status, TLS mode, page rules, cache rules, WAF and rate limit rules, origin rules, redirect rules.
- **Servers:** web server and PHP-FPM configs, process manager programs, `/etc/cron.d` files, firewall rules, TLS certificate paths, installed runtime versions.
- **Registrar and hosting settings:** domain records, mailbox and forwarder lists, nameservers.
- **Application config that is not in git:** the names, never the values, of production environment keys, queue and scheduler settings, storage and bucket names.

Rules:

- Store the capture in the plan folder, inline in the chapter or as `assets/pre-change-<surface>-YYYY-MM-DD.txt` when it is longer than a screen.
- Redact secrets. Record key names and non-secret values. Never paste API tokens, passwords, or full `.env` contents.
- Date the capture and name the deploy SHA or server state it belongs to, because settings drift.
- Check that the capture can be restored before changing anything. Run the config test on a saved file, or import a DNS export into a test zone.
- Write the restore steps, not just the dump: the command, the UI path, or the API call that puts the old values back.
- A phase that changes external configuration without a capture stays open. Capture first, or record it as blocked.

## Execute a plan

1. Read the README, then the chapters in order. Read the linked ADRs before changing code.
2. Check `status` and `## Progress`. Do not start a phase whose prerequisite is open.
3. Work one phase at a time. Do not combine a cutover with cleanup, or an approval gate with the work it gates.
4. Before a phase that changes external configuration, confirm the capture in the chapter is current and the restore steps work. If the capture is missing, take it first; a phase without one stays open.
5. Run the phase verification. If it fails, leave the phase open and record the failure.
6. Tick the chapter boxes and the README phase box in the same commit. Put the evidence on the tick line.
7. Update `updated` in the front matter and add a change-log row when scope, status, or a decision changes.
8. If the work reveals a durable project convention, write it into `AGENTS.md` or the project's rule files in the same change.

### Ticking rules

- Tick only after the stated verification passes. Intent is not evidence.
- A phase with one open task stays unticked.
- If a phase is deliberately closed without the work, tick it and say so: `- [x] Phase 5. Retire the jobs (closed 2026-11-20 as keep, no deletions)`.
- Markdown task lists have two states. Do not use `[~]`, `[/]`, emoji, or a second symbol. Use a `**Blocked:**` line under an open item.
- Keep the `N of M phases complete` line in sync in the same edit.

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

## Restructure a legacy plan

1. Create the numbered folder. If the plan predates an existing plan, insert it in date order and renumber the later plans once. After that, freeze the numbers.
2. Split the body into chapters by phase or topic. Keep the original section numbers.
3. Write the README with front matter, outcome, progress, plan map, decisions, related links, and a change log built from the source.
4. Move the old status and date lines into front matter and the change log.
5. Update every cross-reference.
6. Verify the old and new checkbox counts match before deleting the source. Content must not be lost in a restructure.

A migrated plan may have phase boxes ticked from the plan's own status line while the chapter boxes were never reconciled. Add a `**Legacy note:**` line explaining the gap. Do not silently tick stale boxes.

## Review an existing plan

Check these in order:

1. **Status honesty.** Does `status` match the progress boxes and the actual repo state?
2. **Evidence.** Does every ticked phase have a command, result, and date? Untick anything ticked on intent.
3. **Stale numbers.** Do data-driven items cite a date? Re-run the search, analytics, database, or benchmark query before trusting them.
4. **Broken links.** Check relative links and ADR references in both the prose and the front matter.
5. **Scope drift.** Did a decision change without a change-log row or a new ADR?
6. **Safety.** Does the plan authorize a deploy, data deletion, or spending without an explicit approval gate? Does every phase that changes external settings have a dated capture and restore steps?
7. **Structure.** Is the README still an index, or has the body grown back into it? Split chapters when it has.
8. **Registry parity.** Does the registry row match the plan's status, date, and progress?
9. **Append-only history.** Was a plan deleted, renumbered, or a change-log row rewritten?
10. **Skim pass.** Read only the headings, the first line under each, bold leads, tables, and checkboxes. State the outcome, current phase, next action, and blockers from that alone. If you cannot, rewrite the structure instead of adding a summary.

Fix structural defects in place: links, status text, registry rows, typos, and progress counts. A plan that no longer matches reality is not a typo. Supersede it or mark it blocked, and record why.

## Common rationalizations

| Rationalization | Reality |
| --- | --- |
| "It is a small migration, a plan is overhead" | A migration with a rollback and a verification window is exactly what a plan is for. One page is enough. |
| "The issue tracker already has the tasks" | The tracker does not carry the gates, the verification commands, the rollback, or why a phase must not be combined. |
| "I will write it once I know the steps" | The plan is how you find the steps. Write the first phase, leave the rest open, and update it as you learn. |
| "The registry is stale but the plan is right" | A reader who trusts the registry will not open the plan. Update both in the same edit. |
| "I will tick it now, the check will pass" | A tick is a claim that verification ran. Tick after the command, and put the result on the line. |
| "The box is basically done" | A phase with one open task stays unticked. "Basically" is how progress drifts from reality. |
| "This decision changed, I will edit the old plan" | The old plan is history. Supersede it, or record the change in the log and a new ADR when the decision is durable. |
| "The capture is in the dashboard, I can look it up" | The dashboard will show the new values after the change. The old ones are gone without a capture. |
| "Nobody will read the whole plan" | Correct. That is why the first screen, the headings, and the bold leads must carry the outcome and the next action. |

## Anti-patterns

- A plan with no verification, only a task list.
- A status, blocker, gate, or decision buried in the middle of a paragraph.
- Prose where a table would answer faster, or a paragraph longer than four lines.
- A checkbox with two actions, or a reason inside the box.
- An `## At a glance` line that disagrees with `## Progress`.
- A checklist that is ticked on intent, or a status table that drifts from the boxes.
- A registry row that says `active` while the plan is complete.
- Renumbering sections or plan folders to "tidy up".
- Deleting a finished plan, or reusing its number.
- Putting secrets, tokens, or production data in a plan.
- A plan that quietly authorizes a deploy, a bulk delete, or a purchase.
- Changing DNS, a CDN, a server, cron, or production environment keys with no record of the last working values.
- A plan that reverses an accepted ADR without a new ADR.
- A plan that is actually a design document, a meeting transcript, or a changelog.
- Twenty new files when one chapter and three phases would do.
- A small change split into pre-flight, implementation, and verification phases.

## Portability

This skill is self-contained. Install it with the skills CLI:

```bash
npx skills add prajwal89/agent-skills --skill planning
```

Or copy the `planning/` directory into the repository's skill location, such as `.agents/skills/`, `.claude/skills/`, or the equivalent. Then fill the Project profile table. Run `scripts/bootstrap.sh` to create the plans directory, registry, and contract, and `scripts/plan-lint.sh` to check the result. It needs no path outside its own folder.

## Reference

- `reference.md`: full README and chapter templates, a filled example, front matter reference, status transitions, registry format, bootstrap steps, linter and list usage, audit report format, and worked examples.
- `scripts/plan-lint.sh`: dependency-free checks for numbering, front matter, progress counts, chapter links, registry parity, and broken links.
- `scripts/plan-list.sh`: lists open plans with status, progress, and the next open phase, with filters for status, tag, age, and text.
- `scripts/bootstrap.sh`: creates the plans directory, registry, and project contract, and skips files that already exist.
