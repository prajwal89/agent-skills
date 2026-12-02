---
name: architecture-decision-records
description: "Creates, maintains, and audits Architecture Decision Records (ADRs). Use when asked to write or record an ADR, decision record, or decision log; when a design choice, trade-off, exception, retention, retirement, or incident response would surprise a future reader; when a plan, audit, or cleanup changes an accepted decision; when superseding or deprecating an ADR; or when setting up an ADR practice in a new project. Covers numbering, status lifecycle, partial supersession, the index, cross-linking rules and plans, validation, and review."
---

# Architecture Decision Records

An ADR is a short record of a choice that a future reader would otherwise question or undo. It answers three questions: what forces made the obvious option wrong, what was decided, and what the decision costs.

The project's own ADR index is the authority. This skill is the workflow. Read the index before changing an odd-looking pattern, and follow the target project's naming, statuses, and layout over the defaults here.

## Before you write: find the existing convention

Inspect the repository before drafting anything. Look for an existing ADR set, the project instructions, and any ADR tooling: a `docs/decisions/` or `docs/adr/` directory, an `.adr-dir` file, or an `adr-tools` setup. An established convention overrides the defaults below.

Match:

- **Location and file extension:** the existing directory and markup, Markdown or reStructuredText.
- **Numbering and filenames:** continue the sequence and the existing pattern. Do not restart at `0001`, and do not introduce a second scheme.
- **Heading and metadata:** reuse the project's heading set and fields instead of this template's. A `# ADR-001:` heading with `## Status` sections is a different format from `# 0001. Title` with a metadata list.
- **Statuses, index, and dates:** use the status vocabulary, index table, and date format the project already uses.

If the evidence conflicts, with two ADR directories or a heading style that does not match the filenames, surface the conflict instead of adding a third convention. Apply the profile defaults only when no convention can be established, and record that choice.

## Project profile

Fill this once per repository. If ADRs already exist, copy their conventions instead of these defaults.

| Setting | Default | Notes |
| --- | --- | --- |
| Directory | `docs/decisions/` | One flat directory. Use subdirectories only if the project already does. |
| Index | `docs/decisions/README.md` | The table of every ADR, plus the template and status rules. |
| Filename | `NNNN-kebab-case-title.md` | Four digits, never reused. |
| Heading | `# NNNN. Title` | Must match the filename number. |
| Statuses | Proposed, Accepted, Superseded, Deprecated | Add `Rejected` and `Withdrawn` only if the project uses them. |
| Date | `YYYY-MM-DD` | The decision date, not the last edit date. |
| Required metadata | Status, Date, Related | Add `Supersedes`, `Superseded by`, and `Updated` when they apply. |
| Required sections | Context, Decision, Consequences | Optional: `Rules that make this safe`, `Options considered`, `Update (date)`. |

The full template, status model, bootstrap steps, and worked examples are in `reference.md`. The consistency checker is `scripts/adr-lint.sh`.

## When a record is warranted

Write one when the choice:

- looks surprising, inconsistent, or deliberately old-fashioned in the code;
- accepts a real risk, a known gap, or a temporary exception;
- rejects a tempting alternative that a reader would otherwise try;
- retains, retires, or refuses to delete code, data, or a dependency;
- changes an operational setting after an incident, a benchmark, or an audit;
- is expensive or irreversible to undo, such as a data loss, a schema change, a vendor lock-in, or a public contract;
- crosses layers, services, or versions and the reason will not survive in a commit message;
- is a stop sign: "do not clean this up", "do not add a second path".

Do not write one for:

- a routine framework or language pattern, or a style rule a linter can enforce;
- how to execute a multi-step change, which belongs in a plan;
- naming or vocabulary, which belongs in the glossary;
- a changelog entry or a status update;
- a decision with no alternative and no consequence;
- a design specification. Keep the ADR under about two pages and link the plan or design document.

Keep the artifacts separate:

| Artifact | Answers | Lifetime |
| --- | --- | --- |
| ADR | Why this choice, and what it costs | Durable, append-only |
| Plan | How and when to execute it | Until complete |
| Rule | What to do in this path | Durable until changed |
| Glossary | What we call it | Durable |

## The contract

1. **One decision per record.** Split unrelated choices. A single coherent change may have several coordinated parts, such as a schema change plus its index, but do not bundle unrelated topics. A decision may have several rules that follow from it.
2. **Context carries the evidence.** File paths, counts, measurements, dates, versions, audit or issue IDs, and the failed alternative. A reader must be able to verify the premise.
3. **Decision says what to do and what not to do.** Name the scope, the non-goals, and the things that must not be "fixed".
4. **Consequences include the cost.** What becomes easier, what becomes harder, what residual risk is accepted, and what would trigger a revisit.
5. **Accepted history is append-only.** Do not rewrite an accepted decision. Add a factual update, or write a new ADR and mark the old one superseded.
6. **Numbers are permanent.** Never reuse, renumber, or backfill one. A gap is investigated, not filled.
7. **The index is part of the record.** Every ADR gets a row, and every row points to an existing file.
8. **Link the code.** Cite the paths, tests, rules, plans, and audits that the decision touches.
9. **Write it in the same change as the decision.** A record written later from memory loses the evidence.
10. **Keep it short.** One page is normal. Two pages is the ceiling.

## Workflow

### 1. Check for an existing decision

```bash
grep -rnE "<topic>|<path>|<setting>" docs/decisions
```

Read the index and every matching record. If the decision has not changed, update the record only for facts such as a date, a measurement, or a status. If the decision has changed, go to step 6 and supersede it.

### 2. Allocate the number

```bash
ls docs/decisions/[0-9][0-9][0-9][0-9]-*.md 2>/dev/null | sort | tail -1
```

If nothing prints, the directory is empty; start at `0001`.

Take the next number. If the highest is `0037`, create `0038-<slug>.md`. If a gap exists, leave it. Do not fill a gap and do not renumber to make the sequence tidy.

### 3. Draft the record

Copy the template from `reference.md`. Complete the metadata first.

- **Status:** start with `Proposed` if the decision needs approval. Use `Accepted` only when the person who owns the decision has agreed.
- **Date:** the date the decision was made.
- **Related:** code paths, tests, rules, plans, audits, issues, dashboards, and prior ADRs.
- **Supersedes / Superseded by:** exact ADR numbers. For a partial supersession, name the clause.

Then write the three sections:

- **Context:** the forces, the constraints, the evidence, and the option that looked right but is not. Include what was measured and when. State the risk plainly.
- **Decision:** active voice, bullets. Say what will be done, where, and what will not be done. Include the guardrails that make the decision safe when the code cannot enforce them.
- **Consequences:** positive and negative. Name the residual risk, the blast radius, the rollback, and the trigger that would reopen the decision.

If the decision needs mandatory rules that reviewers must apply, add `## Rules that make this safe`, or put the rules in the project's rule files and cite the ADR. Do not duplicate a whole rule file into the ADR.

### 4. Update the index

Add one row in number order:

```markdown
| [0038](0038-short-slug.md) | One-line decision | Accepted |
```

The link text is the number. The link target is the filename. The status is the ADR's current status, shortened if needed. Keep the one-line decision a summary, not a second title.

### 5. Cross-link the decision

Put the ADR number where the next reader will need it:

- the rule file that enforces it, for example `.ai/rules/eloquent.md`;
- the plan that executes it;
- the audit finding that raised it;
- the code comment above the surprising line;
- the test that protects it.

A record that nothing links to will not be read. A rule that cites an ADR should state the rule, not repeat the whole record.

### 6. Supersede, do not rewrite

When an accepted decision changes:

1. Write a new ADR that states the new decision and names the old one.
2. In the new ADR, add `- **Supersedes:** ADR-XXXX`, or the exact clause for a partial supersession.
3. In the old ADR, change only the status line to `Superseded by ADR-YYYY` or `Superseded for <scope> by ADR-YYYY; the rest stands`. Leave Context, Decision, and Consequences untouched.
4. Update both index rows.
5. Update every rule, plan, and code comment that cited the old decision.

Do not delete the old file. Do not edit its history to match the new decision. If the change is only a fact such as a measurement, a date, a link, or a status, append:

```markdown
## Update (YYYY-MM-DD)

What changed and why. Link the evidence.
```

Add `- **Updated:** YYYY-MM-DD` to the metadata. Never use an update section to reverse the decision.

### 7. Validate

Run the linter if it is available:

```bash
# Adjust the path if the skill is installed elsewhere.
bash .agents/skills/architecture-decision-records/scripts/adr-lint.sh docs/decisions
```

Then check manually:

- [ ] The filename number, H1 number, and index label match.
- [ ] The index has exactly one row for the file, and the link resolves.
- [ ] The status is one the project uses, and a superseded record names a real successor.
- [ ] Every relative link resolves.
- [ ] The record has Context, Decision, and Consequences.
- [ ] The decision names the scope and at least one thing it does not authorize.
- [ ] The consequences name a cost, a residual risk, and a revisit trigger.
- [ ] No secrets, tokens, customer data, or private hostnames.
- [ ] The project's copy rules are followed, for example no em dashes or en dashes.
- [ ] The ADR number appears in at least one rule, plan, code comment, or test.

### 8. Commit

Ship the record with the change it describes. A separate commit is acceptable when the decision was made in a review or an incident. Use a message that names the decision, for example:

```text
docs(adr): record PostgreSQL-only datastore
```

## Using ADRs while working

- Before a cleanup, refactor, dependency upgrade, or "obvious fix", read the index and the relevant records. The odd pattern may be deliberate.
- If the code disagrees with an accepted ADR, follow the ADR for new work and note the drift. Do not silently change the code to match the code.
- If the ADR is wrong, supersede it first or in the same change, then change the code. A code change that contradicts a live ADR is a defect in the change.
- If a plan changes a decision, the plan links to the ADR and the ADR is updated or superseded in the same change.
- If the decision produces a durable rule, write the rule in the project's rule file and cite the ADR. The ADR explains why; the rule tells the next agent what to do.

## Keeping the set healthy

Audit the ADR set when it grows, before a major refactor, or when a new reader joins. Report findings by severity:

1. **Broken structure:** index or file mismatch, duplicate or malformed numbers, missing sections, unknown status, missing supersession target.
2. **Stale truth:** a status that says `Accepted` while the code or rules do the opposite; an `Accepted (temporary)` whose removal date has passed; a supersession chain that is not reflected in the index or rules.
3. **Weak records:** no evidence, no rejected alternative, no consequences, no revisit trigger, multiple decisions in one file.
4. **Reachability:** records that no rule, plan, code comment, or test cites. Add the link or retire the record through a new ADR.
5. **Hygiene:** broken links, secrets, stale measurements, copy-rule violations.

Fix structural defects in place, such as links, status text, index rows, and typos. Do not fix a changed decision by editing the old record; supersede it.

## Common rationalizations

| Rationalization | Reality |
| --- | --- |
| "The code is self-documenting" | Code shows what was built. It does not show the forces, the rejected alternative, or what must not be "cleaned up". |
| "It is obvious, nobody will question it" | Obvious choices are the ones a future reader silently reverses. The surprising ones get argued about first. |
| "We will write it once the migration lands" | A record written from memory loses the measurements, dates, and failed alternative that made it necessary. |
| "The plan already explains it" | Plans close. The record is the durable copy of the reason, and the rules and code comments cite it. |
| "It is one small change, an ADR is overhead" | One record prevents the same two-hour debate from opening again six months later. |
| "The accepted record is now wrong, I will correct it" | Rewriting it destroys the only copy of why the old decision was made. Supersede it instead. |
| "I will link it and add the index row later" | An unindexed, uncited record is invisible. Do both in the same change. |

## Anti-patterns

- A design document, meeting notes, or a task list wearing an ADR heading.
- Several unrelated decisions in one record.
- "Accepted" with no evidence and no consequence.
- Rewriting an accepted decision so the history looks consistent.
- Deleting or renumbering a superseded record.
- A status that disagrees with the code, the rules, or the index.
- An index row that links to the wrong file or a missing file.
- A record with no rejected alternative, so the reader cannot tell whether the obvious option was considered.
- A record that no rule, plan, code comment, or test cites.
- Recording a style preference that a formatter or linter already enforces.
- Secrets, tokens, customer data, or private infrastructure details in the context.
- Writing the ADR weeks later from memory.
- A plan that quietly reverses an ADR without a supersession.

## Portability

This skill is self-contained. Install it with the skills CLI:

```bash
npx skills add prajwal89/agent-skills --skill architecture-decision-records
```

Or copy the `architecture-decision-records/` directory into the repository's skill location, such as `.agents/skills/`, `.claude/skills/`, or the equivalent. Then fill the Project profile table, run `scripts/bootstrap.sh` to create the ADR directory and index, and follow the bootstrap steps in `reference.md`. It needs no path outside its own folder.

## Reference

- `reference.md`: full template, status transitions, partial supersession, bootstrap for a new project, linter usage, audit report format, stale-document detection with append-only change logs, and worked examples from the reference implementation.
- `scripts/adr-lint.sh`: dependency-free consistency checks for numbering, headings, metadata, sections, index parity, and supersession targets.
