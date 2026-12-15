# Changelog

All notable changes to these skills. Newest first.

Updates are published to `main`, and each consuming project pins the commit it has in
`skills-lock.json`. Tags mark update-worthy points; they are for readers and release
notes, because the CLI installs by commit rather than by tag.

## Unreleased

### Added

- `audit-output` skill: puts every audit's artifacts in
  `<docs-root>/audits/{audit_type}/{YYYY-MM-DD}_{audit-name}/` (kebab-case
  audit name), one folder per run with unrestricted contents, including
  audit-type naming, run dating and naming (with date inference for old
  audits), producer-tool output-dir overrides, reorganizing scattered audit
  folders with `git mv` and reference fixes, and a secrets scan before
  committing audit evidence.
- `scripts/audit-lint.sh`: dependency-free structural checks for an audits
  tree (kebab-case type folders, `YYYY-MM-DD_{audit-name}` run folders with
  legacy date-only folders warning instead of failing, stray `*-audit/`
  siblings as warnings), with fixture tests.

## v1.1.0 - 2026-12-05

Second release.

### Added

- `planning` skill: when a plan is warranted, the numbered folder layout, YAML front
  matter, the README and chapter contracts, the 30 second skim test, execution and
  ticking rules, the status lifecycle, external configuration capture, legacy plan
  migration, and the review pass.
- `reference.md`: full templates, a filled example, the front matter and status models,
  the registry format, bootstrap steps, linter and list usage, the audit format, worked
  examples, and the review checklist.
- `scripts/plan-lint.sh`: dependency-free checks for numbering, front matter, progress
  counts against the ticked boxes, chapter links, registry parity, and broken links.
- `scripts/plan-list.sh`: lists active, blocked, and proposed plans with progress and
  the next open phase, with filters for status, tag, age, and text.
- `scripts/bootstrap.sh`: creates the plans directory, an empty registry, and a project
  contract, and skips files that already exist.
- Fixture tests for the plan linter, lister, and bootstrap.

### Changed

- CI runs ShellCheck across every skill's scripts, not only the ADR skill.

## v1.0.0 - 2026-12-02

First release.

### Added

- `architecture-decision-records` skill: when a record is warranted, the one-decision
  contract, draft workflow, index upkeep, cross-linking to rules and plans, supersession
  including partial supersession, and an audit pass with severity classes.
- `reference.md`: full template, status model, worked examples, bootstrap steps, linter
  reference, and the stale-document and append-only change-log guidance.
- `scripts/adr-lint.sh`: dependency-free structural checks for filenames, headings,
  metadata, sections, statuses, supersession targets, index rows and labels, number
  gaps, and relative links.
- `scripts/bootstrap.sh`: creates the ADR directory, index, and a first record, and
  skips files that already exist.
- Fixture tests for the linter and bootstrap, plus CI running ShellCheck and the tests.
