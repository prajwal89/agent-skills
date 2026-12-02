# agent-skills

Portable `SKILL.md` files for coding agents, installed from GitHub with the
[skills CLI](https://github.com/vercel-labs/skills). Plain Markdown plus a small
bash checker, no runtime dependencies.

## Skills

| Skill | What it does |
| --- | --- |
| [`architecture-decision-records`](skills/architecture-decision-records/SKILL.md) | Creates, maintains, and audits Architecture Decision Records: numbering, status lifecycle, partial supersession, the index, cross-links to rules and plans, a consistency checker, and a bootstrap script |

## Install

Install one skill into the current project:

```bash
npx skills add prajwal89/agent-skills --skill architecture-decision-records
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

## Development

```bash
bash tests/run.sh          # fixture tests for the linter and bootstrap
shellcheck -x skills/architecture-decision-records/scripts/*.sh tests/run.sh
```

The test suite builds each fixture in a temporary directory: a valid set,
a missing index row, a mismatched index label, a missing section, a supersession
that names a missing ADR, a number gap, a missing `Related` line, and the
bootstrap behaviour in three cases. CI runs both commands on every push.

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
