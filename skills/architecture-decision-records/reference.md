# ADR reference

Supporting material for `SKILL.md`: the full template, the status model, supersession patterns, setup for a new project, the linter, an audit format, stale-document checks, and worked examples.

## Full template

```markdown
# NNNN. Title

- **Status:** Proposed | Accepted | Accepted (temporary) | Superseded by ADR-XXXX | Deprecated
- **Date:** YYYY-MM-DD
- **Related:** code paths, tests, rules, plans, audits, issues, prior ADRs
- **Supersedes:** ADR-XXXX, or the exact clause of ADR-XXXX (optional)
- **Updated:** YYYY-MM-DD (optional, for factual amendments)

## Context

What forces are at play? What makes the obvious choice wrong? What was measured, when, and with what? Which constraints, incidents, audits, or versions apply? Which alternatives were considered and why were they rejected? State the risk plainly.

## Decision

What we will do, where, and what we will not do. Use active voice and bullets. Name the scope, the non-goals, and the guardrails that make the decision safe. If the decision is temporary, name the removal condition and the date.

## Consequences

What becomes easier. What becomes harder. What residual risk is accepted. What must be revisited, and which trigger would reopen the decision. What the rollback is, and what it costs.

## Rules that make this safe (optional)

Mandatory rules that follow from the decision when the code cannot enforce them. Keep them imperative and short. Put path-scoped rules in the project's rule files and cite this ADR.

## Update (YYYY-MM-DD) (optional)

A factual amendment. Do not use this section to reverse the decision.
```

## Filled example: a stop sign

Adapted from a cleanup that proposed deleting code which was deliberately retained. This is the shape of the record that stops the next scan.

```markdown
# 0009. Intentionally retained dormant code

- **Status:** Accepted
- **Date:** 2026-11-16
- **Related:** `app/Importers/`, `app/Http/Controllers/LocalPreviewController.php`, `docs/plans/002-dead-weight-cleanup/README.md`

## Context

The dead-weight cleanup audited code with no live callers and proposed deleting it. Three groups look dead to grep but are deliberately kept: a local-only preview controller, six scheduler jobs whose schedule calls are commented out, and an importer subsystem whose schedule calls are commented out.

Deleting them would remove the owner's manual preview entry point, the ability to re-enable background jobs without restoring code, and an import pipeline plus a large `imported_rows` table that is temporarily disabled rather than retired. The cleanup plan is a transient document. This ADR is the durable stop sign for future scans.

## Decision

- Keep `app/Http/Controllers/LocalPreviewController.php` and its local-only route. Do not build production features in it.
- Keep the six scheduler jobs and their commented schedule calls. They are disabled, not retired.
- Keep the importer subsystem, its admin resource, its migrations, and the `imported_rows` data.
- Do not drop the table or delete the migrations in a database cleanup. Confirm the import targets are still wanted before re-enabling.
- When a later cleanup removes a class one of these files references, remove only that import or call.

## Consequences

- Dead-code scans will keep flagging these files and the table. Link back to this ADR instead of deleting them.
- Re-enabling any of them requires a product decision, uncommenting the schedule call, and verifying the schedule.
- If one of these decisions changes, add a new ADR and mark this one superseded. Do not silently delete the code because a cleanup plan calls it dead weight.
```

## Status model

| Status | Meaning | Allowed edits |
| --- | --- | --- |
| Proposed | Written, not approved. No code should depend on it. | Edit freely until accepted. |
| Accepted | Follow it now. | Fix facts with an `Update` section. Change the decision only with a new ADR. |
| Accepted (temporary) | Follow it, but a dated removal or replacement plan exists. | Update the date and status. Supersede when the plan completes. |
| Superseded | Replaced wholly or in part. | Status line and index only. Keep the file. |
| Deprecated | No longer recommended, but not replaced. | Status line and index. Explain in an update. |
| Rejected / Withdrawn | A proposal that was not accepted. | Keep it for history. Do not implement it. |

Use one status value. Do not write `Accepted (mostly)` or `Proposed/blocked`. Qualifiers are allowed only when they add a fact, such as `Accepted (temporary; remove after the 2027-01 migration)`.

`Date` is the date the decision was made. For a `Proposed` record, use the date the proposal was written. When the proposal is accepted, update `Date` to the acceptance date, or add `- **Accepted:** YYYY-MM-DD` if the project wants to preserve both dates.

## Supersession patterns

### Full supersession

The new record replaces the old decision completely.

```markdown
# 0042. Use a single queue backend

- **Status:** Accepted
- **Supersedes:** ADR-0028
```

In the old record, change only the status line:

```markdown
- **Status:** Superseded by ADR-0042
```

### Partial supersession

The new record replaces one clause and leaves the rest standing.

```markdown
# 0043. Keep Smart Tiered Cache off

- **Status:** Accepted
- **Supersedes:** the Tiered Cache toggle clause of ADR-0034
```

```markdown
# 0034. Edge and origin transport tuning

- **Status:** Accepted (the Tiered Cache toggle decision is superseded by ADR-0043)
```

The old record keeps its Context, Decision, and Consequences. The new record must say which clauses still stand, or link to the old record for them.

### Factual update

Use an update section when the decision has not changed but a fact has.

```markdown
## Update (2026-11-22)

The production cutover completed. The rollback window is open until 2026-11-25. Nothing in the decision changes.
```

Add `- **Updated:** 2026-11-22` to the metadata. Do not use an update to add a new decision or to make the old reasoning look better.

### Rejected proposal

A record can stay `Proposed` and never be accepted. Mark it `Rejected` with the reason, or leave it `Proposed` with a decision line that says what would be needed to accept it. Do not delete it. A rejected option is evidence that the alternative was considered.

## Index conventions

The index is a table, one row per ADR, in number order:

```markdown
| ADR | Decision | Status |
| --- | --- | --- |
| [0001](0001-global-model-unguard.md) | Global `Model::unguard()` | Accepted (deliberate, permanent) |
| [0002](0002-blade-and-inertia-hybrid.md) | Blade public site + Inertia user area | Accepted |
```

Rules:

- The link text is the four-digit number.
- The link target is the filename, without a path.
- The one-line decision is a summary, not a second title.
- The status matches the ADR, shortened if needed.
- The table is in ascending number order.
- The README also carries the template and the status definitions, so a new contributor can write a record without reading this skill.

## Bootstrap a new project

### 1. Create the directory and index

```bash
mkdir -p docs/decisions
```

Write `docs/decisions/README.md`:

````markdown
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
- **Related:** audit IDs, files, issues

## Context

What forces are at play? What makes the obvious choice wrong?

## Decision

What we will do, and what we will not do.

## Consequences

What becomes easier, what becomes harder, and what must be revisited.
```

Statuses: `Accepted` means follow it now. `Accepted (temporary)` means follow it but a dated removal plan exists. Do not silently change an accepted ADR. Add a new one and mark the old one superseded.
````

The README skeleton uses a four-backtick outer fence because it contains a template in a triple-backtick fence. Keep that nesting if you copy it.

### 2. Record the practice itself (optional)

```markdown
# 0001. Record architecture decisions

- **Status:** Accepted
- **Date:** YYYY-MM-DD
- **Related:** `docs/decisions/README.md`

## Context

Choices that look surprising in the code are re-litigated or silently reversed when the reason is not written down. Commit messages and plans are not durable enough: plans close, and commits are hard to find.

## Decision

- Record every decision that would surprise a future reader in `docs/decisions/`, one record per decision.
- Number records sequentially and never reuse a number.
- Keep accepted records append-only. Supersede them with a new record.
- Link each record from the rule, plan, code comment, or test that depends on it.

## Consequences

- The repository gains a small, durable decision log.
- Every surprising pattern has a place to explain itself.
- Writing the record takes time, and a record without evidence is worse than no record.
```

### 3. Give agents and contributors a pointer

Add a short rule to `AGENTS.md`, `CONTRIBUTING.md`, or the project's rule files:

```markdown
- Read `docs/decisions/` before changing an odd-looking pattern. Add an ADR when a choice would surprise a future reader. Do not silently reverse an accepted ADR; supersede it.
```

### 4. Add the linter

Copy `scripts/adr-lint.sh` into the project, for example at `scripts/adr-lint.sh`. Run it locally:

```bash
bash scripts/adr-lint.sh docs/decisions
```

Add it to CI or a pre-commit hook when the set is large enough that drift is likely. The script is dependency-free and works on Linux and macOS.

## Linter

`scripts/adr-lint.sh` checks the structure, not the quality, of the records.

```bash
bash scripts/adr-lint.sh docs/decisions
```

Exit codes:

- `0`: no structural errors. Warnings may exist.
- `1`: at least one structural error.

Checks:

- Filename matches `NNNN-kebab-case-title.md`.
- The H1 starts with the same number as the filename.
- Status and Date metadata exist. Related is a warning when missing.
- Context, Decision, and Consequences sections exist.
- The status starts with a known value.
- A status that names a superseded or deprecated ADR points to an existing file.
- Every ADR file has an index row.
- Every index row links to an existing file, and the link label matches the target number.
- Number gaps and broken relative links are warnings.

Limitations:

- It does not judge whether the decision is good, well evidenced, or still true.
- It does not check external URLs.
- It assumes one flat directory, four-digit numbers, and a `README.md` index.
- It does not check the project's copy rules. Add a grep for banned characters if the project has one.

## Audit report format

Report findings by severity so the reader can fix the dangerous ones first.

```markdown
| Severity | Location | Finding | Action |
| --- | --- | --- | --- |
| High | `README.md:17` | Row `[0012]` links to `0011-tag-tool-position-ordering.md` | Change the label to `0011` |
| Medium | `0019-...md:6` | Link to a removed plan | Point to the replacement plan or remove the link |
| Low | `0034-...md:3` | Status is accurate but long | Shorten the index row, keep the ADR text |
```

Rules for the audit:

- Structural defects such as index rows, link labels, broken links, and typos can be fixed in place.
- A decision that no longer matches the code is not a typo. Supersede it with a new ADR.
- An `Accepted (temporary)` whose removal date has passed is a finding, even if the code still works.
- A record that no other file cites is a reachability finding. Add the citation or retire the record.
- Do not rewrite an accepted Context, Decision, or Consequences section to make it match the present.

## Stale documents and append-only change logs

An ADR does not go stale: a changed decision is superseded. Other documents do go stale while still reading as authoritative, such as plans, audits, runbooks, subsystem READMEs, and `AGENTS.md`. Decide from version control, not from how confident the document sounds:

```bash
doc=docs/plans/012-rate-limits/README.md
code=app/Http/Middleware/RateLimit.php
doc_rev=$(git log -1 --format=%H -- "$doc")
code_rev=$(git log -1 --format=%H -- "$code")
if [ "$doc_rev" = "$code_rev" ]; then
  echo "current: changed together"
elif git merge-base --is-ancestor "$doc_rev" "$code_rev"; then
  echo "stale: code changed after the doc"
elif git merge-base --is-ancestor "$code_rev" "$doc_rev"; then
  echo "current: doc changed after the code"
else
  echo "can't tell"
fi
```

Unordered history, from a rebase, a divergent branch, or a shallow clone, means "can't tell". Report it that way; never call an undetermined document current.

When you correct a document that carries a dated change log, append an entry that explains why:

```markdown
## 2026-12-02

Corrected the rate limit table after ADR-0042 lowered the burst allowance. The row for the upload endpoint was already wrong before that change.
```

Never rewrite or collapse earlier entries. Git holds the old text; the log holds the reasons, and rewriting it destroys the only copy of them. The same rule protects the ADR `## Update (YYYY-MM-DD)` section and the index: append, never rewrite an accepted record to look consistent.

## Worked examples

These patterns come from ADR sets that have run in production for months. Adapt the numbers, paths, and providers to your own project.

### The index is a map, not decoration

The README table is the entry point. Rules cite ADR numbers, plans link to the records, and code comments point at the decision above a surprising line. That only works if the index is accurate.

In that project, one row was labeled `[0012]` but linked to `0011-per-tag-ordering.md`, and no `0012` file existed. The ADR itself was numbered 0011. The link opened, so a reader would not notice the mismatch, but the index claimed a record that did not exist and hid the number that did. The linter catches this by checking the label and the target separately.

Lesson: validate the label, the target, and the file. A working link is not an accurate index.

### Partial supersession must be precise

ADR 0034 decided, among other things, that both Tiered Cache toggles should be on. After a cache-fill incident, ADR 0037 superseded only that clause. The old status line says the Tiered Cache toggle decision is superseded by 0037, and the new record says the rest of 0034, including kernel tuning, nginx keepalive, worker limits, the `www` redirect, and the decision not to use Argo, still stands.

Lesson: name the clause. A full supersession would have thrown away five decisions that were still true.

### Accepted risk needs guardrails

ADR 0001 keeps a global `Model::unguard()` call. The decision accepts a real risk: a single unchecked array can set privileged columns. Because the model layer cannot enforce the safe path, the record adds mandatory call-site rules, and those rules are mirrored in the project's rule file for the model layer. Reviewers are told to check where an array came from, not what the model declares.

Lesson: when the code cannot enforce the decision, write the guardrails in the record and put the actionable version where reviewers will read it.

### Evidence beats opinion

ADR 0037 records the incident date, the Ray ID, the origin response time, the failure counts for each request class, the experiment that ruled out the origin protocol, and the pass counts after the change. A reader can reproduce the reasoning instead of trusting the conclusion.

Lesson: context should contain the measurements, dates, and counts that made the decision necessary. "It was slow" is not evidence.

### Retirement is a decision

Several records retire a provider, a table, a module, or a pipeline. They say what was deleted, what data was retained, why the retention is deliberate, and how long the rollback window stays open. They also say which historical columns and rows must not be dropped without a separate decision.

Lesson: deleting code or data is not a cleanup detail. Record the retention and rollback plan, and make the irreversible step its own decision.

### Plans execute, ADRs decide

The repository's migration and tuning plans link to the ADRs that authorize them. When a plan changes an accepted decision, the ADR is superseded in the same change. The plan carries the steps, dates, verification, and rollback. The ADR carries the choice and its cost.

Lesson: keep the why in the ADR and the how in the plan. Do not let a plan silently reverse a decision.

### Cross-links make the set usable

The records are cited from project rules, code comments, tests, and plans. A rule states the imperative and cites the ADR for the reason. A test cites the ADR whose behavior it protects. A code comment points at the ADR above the line that looks wrong.

Lesson: an ADR that nothing links to is a dead document. Add the citation where the next reader will be.

## Review checklist

Before merging a new or changed record:

- [ ] Is there exactly one decision?
- [ ] Would a competent reader be surprised by the code without this record?
- [ ] Does the context name the forces, the evidence, and the rejected alternative?
- [ ] Does the decision state the scope, the non-goals, and the guardrails?
- [ ] Do the consequences include a cost, a residual risk, and a revisit trigger?
- [ ] Is the status honest, and does a superseded record name a real successor?
- [ ] Do the filename number, H1 number, and index label match?
- [ ] Do the links resolve?
- [ ] Is anything secret, personal, or environment-specific in the record?
- [ ] Does it follow the project's copy rules?
- [ ] Is it cited from at least one rule, plan, code comment, or test?
- [ ] Is it short enough that someone will read it?
