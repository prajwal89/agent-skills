# agent-skills

Portable `SKILL.md` files for coding agents, installed from GitHub with the
[skills CLI](https://github.com/vercel-labs/skills). Plain Markdown plus a small
bash checker, no runtime dependencies.

## Skills

| Skill | What it does |
| --- | --- |
| [`audit-output`](skills/audit-output/SKILL.md) | Puts every audit's artifacts in `<docs-root>/audits/{audit_type}/{YYYY-MM-DD}_{audit-name}/` (kebab-case audit name), one folder per run with unrestricted contents: naming types, dates, and audits, overriding producer-tool output defaults, reorganizing scattered audit folders, and linting the audits tree |
| [`architecture-decision-records`](skills/architecture-decision-records/SKILL.md) | Creates, maintains, and audits Architecture Decision Records: numbering, status lifecycle, partial supersession, the index, cross-links to rules and plans, a consistency checker, and a bootstrap script |
| [`planning`](skills/planning/SKILL.md) | Creates, maintains, executes, and audits skimmable implementation plans: numbering, YAML front matter, phase checkboxes with evidence, append-only history, the registry, external configuration capture, a consistency checker, a plan lister, and a bootstrap script |

## Install

Install one skill into the current project:

```bash
npx skills add prajwal89/agent-skills --skill audit-output
npx skills add prajwal89/agent-skills --skill architecture-decision-records
npx skills add prajwal89/agent-skills --skill planning
```

List what the repository offers before installing:

```bash
npx skills add prajwal89/agent-skills --list
```

Install globally, or for a specific agent:

```bash
npx skills add prajwal89/agent-skills --skill architecture-decision-records -g
npx skills add prajwal89/agent-skills --skill architecture-decision-records --agent claude-code
```

The CLI writes to `.agents/skills/` in the project (or `~/.agents/skills/` with
`-g`) and links it into the agent directories it detects. Update later with
`npx skills update`. Commit `skills-lock.json` if you want every clone and CI
run to resolve the same version.

## audit-output

Every audit gets one predictable home:
`<docs-root>/audits/{audit_type}/{YYYY-MM-DD}_{audit-name}/`, one folder per
run, grouped by audit type, with anything the audit produces kept next to
its conclusions. The `{audit-name}` is kebab-case. The skill covers choosing
and naming the audit type, dating and naming the run, keeping finished
audits point-in-time, scanning audit
evidence for secrets before committing it, and reorganizing scattered
`*-audit/` folders and loose dated audit files into the structure with
`git mv` plus reference and link fixes.

It ships two files:

| File | Purpose |
| --- | --- |
| `SKILL.md` | The convention, the writing workflow, and the reorganization procedure |
| `scripts/audit-lint.sh` | Dependency-free structural checks for an audits tree |

### Start an audit

```bash
mkdir -p docs/audits/security/$(date +%F)_auth-review
```

Then pass that folder as the explicit output directory to whatever produces
the audit, and add the run to `docs/audits/README.md`. Producer tools often
default to their own output folders; override at call time instead of editing
the tool.

### Check a project

```bash
bash .agents/skills/audit-output/scripts/audit-lint.sh docs/audits
```

Exit code points to structural problems, not to the quality of the audits:

- `0`: no structural errors. Warnings may exist.
- `1`: at least one structural error.

It checks that type folders are kebab-case and run folders are
`YYYY-MM-DD_{audit-name}` with a kebab-case audit name (legacy date-only
folders warn, not fail), and warns about stray `*-audit/` folders beside the
audits root, type folders with no runs, and a missing audits index. It
assumes the `<docs-root>/audits/{audit_type}/{YYYY-MM-DD}_{audit-name}/`
layout; pass another audits root as the first argument for a different docs
root.

### Use it while working

The skill tells the agent to place every audit run under `docs/audits/` by
type, date, and kebab-case audit name. Point your project at it once:

```markdown
- All audits live under `docs/audits/{audit_type}/{YYYY-MM-DD}_{audit-name}/`, where `{audit-name}` is kebab-case (see `docs/audits/README.md`). A run folder may contain any files the audit produces; do not create new top-level audit folders under `docs/`.
```

## architecture-decision-records

An ADR is a short record of a choice a future reader would otherwise question or
undo. The skill covers when a record is warranted, what belongs in one, how to
supersede an accepted decision without rewriting history, and how to keep the
set from rotting.

It ships three files:

| File | Purpose |
| --- | --- |
| `SKILL.md` | The workflow, the contract, and the review checklist |
| `reference.md` | Full template, status model, supersession patterns, bootstrap steps, audit format, worked examples |
| `scripts/adr-lint.sh` | Dependency-free structural checks |

### Bootstrap a project

```bash
cd ~/code/your-project
bash .agents/skills/architecture-decision-records/scripts/bootstrap.sh . docs/decisions
```

That creates `docs/decisions/README.md` (index plus template) and
`docs/decisions/0001-record-architecture-decisions.md`. The second argument is
the ADR directory, so `docs/adr` works too. Both files are skipped if they
already exist.

### Check a project

```bash
bash .agents/skills/architecture-decision-records/scripts/adr-lint.sh docs/decisions
```

Exit code points to structural problems, not to the quality of the decisions:

- `0`: no structural errors. Warnings may exist.
- `1`: at least one structural error.

It checks the filename pattern, the heading number, required metadata and
sections, known statuses, supersession targets, index rows and their link
labels, number gaps (warning), and broken relative links (warning). It assumes
one flat directory, four-digit numbers, and a `README.md` index; adjust the
variables at the top of the script for another convention.

### Use it while working

The skill tells the agent to read `docs/decisions/README.md` before changing an
odd-looking pattern, to record the decision in the same change as the code, and
to supersede rather than rewrite an accepted record. Point your project at it
once, for example in `AGENTS.md` or `CONTRIBUTING.md`:

```markdown
- Read `docs/decisions/` before changing an odd-looking pattern. Add an ADR when a choice would surprise a future reader. Do not silently reverse an accepted ADR; supersede it.
```

## planning

A plan is durable, executable work with phases, evidence, and a rollback. The
skill covers when a plan is warranted, the numbered folder layout, the README
and chapter contract, the 30 second skim test, execution and ticking rules, and
the review pass that catches stale status, unproven ticks, and registry drift.

It ships five files:

| File | Purpose |
| --- | --- |
| `SKILL.md` | The workflow, the contract, the skim rules, and the review checklist |
| `reference.md` | Full templates, a filled example, front matter and status models, the registry, the audit format, and worked examples |
| `scripts/plan-lint.sh` | Dependency-free structural checks |
| `scripts/plan-list.sh` | Lists open plans with status, progress, and the next open phase |
| `scripts/bootstrap.sh` | Creates the plans directory, registry, and project contract |

### Bootstrap a project

```bash
cd ~/code/your-project
bash .agents/skills/planning/scripts/bootstrap.sh . docs/plans
```

That creates `docs/plans/README.md` (the registry) and `docs/plans/AGENTS.md`
(the project contract). The second argument is the plans directory, so
`docs/work/plans` works too. Both files are skipped if they already exist.

### Check a project

```bash
bash .agents/skills/planning/scripts/plan-lint.sh docs/plans
```

Exit code points to structural problems, not to the quality of the plans:

- `0`: no structural errors. Warnings may exist.
- `1`: at least one structural error.

It checks the folder pattern, front matter, title and plan number, statuses and
dates, progress counts against the ticked boxes, chapter links, registry parity,
and broken relative links. It assumes one flat directory, three-digit numbers,
two-digit chapter prefixes, and a `README.md` registry; adjust the variables at
the top of the script for another convention.

### Choose work

```bash
bash .agents/skills/planning/scripts/plan-list.sh docs/plans
bash .agents/skills/planning/scripts/plan-list.sh docs/plans --status=proposed --stale=30
bash .agents/skills/planning/scripts/plan-list.sh docs/plans --tag=security --grep=key
```

The default filter is `active`, `blocked`, and `proposed`. Pass `--all` to
include complete, superseded, and abandoned plans.

### Use it while working

The skill tells the agent to read the plan registry before starting multi-step
work, to tick a box only after its verification passes, and to keep the registry
row in sync. Point your project at it once:

```markdown
- Before a multi-step change, read `docs/plans/`. Write a plan when the work spans more than one file, deploy, or approval gate. Tick a box only after its verification passes. Keep the registry row in sync.
```

## Development

```bash
bash tests/run.sh          # fixture tests for all three skills
shellcheck -x skills/*/scripts/*.sh tests/run.sh
```

The test suite builds each fixture in a temporary directory: a valid ADR set,
a missing index row, a mismatched index label, a missing section, a supersession
that names a missing ADR, a number gap, a missing `Related` line, and the ADR
bootstrap behaviour in three cases. It does the same for plans: a valid set, a
missing registry row, a status and a progress mismatch, an unlinked chapter, a
`proposed` plan with a ticked phase, a number gap, a broken link, the plan
bootstrap, and the `plan-list.sh` filters. It also covers audit-output: a
valid audits tree, a legacy date-only run folder warning, a malformed audit
name and a non-date run folder failing, and a stray sibling audit folder
warning. CI runs both commands on every push.

Each skill is self-contained. To add one, create `skills/<name>/SKILL.md` with
`name` and `description` frontmatter, keep every path it needs inside that
directory, and add a row to the table above.

## Versioning and updates

Changes land on `main`, and each project pins the commit it has in `skills-lock.json`.
Tags such as `v1.0.0` mark update-worthy points for readers and release notes. The CLI
installs by commit, not by tag, so a consumer moves forward with
`npx skills update <skill> -y` and moves back by restoring an older lockfile entry and
running `npx skills install`.

See [CHANGELOG.md](CHANGELOG.md) before updating. A change to a skill's `description`
frontmatter changes when agents invoke it, so it is called out there.

## License

MIT. See [LICENSE](LICENSE).
