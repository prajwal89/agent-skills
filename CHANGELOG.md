# Changelog

All notable changes to these skills. Newest first.

Updates are published to `main`, and each consuming project pins the commit it has in
`skills-lock.json`. Tags mark update-worthy points; they are for readers and release
notes, because the CLI installs by commit rather than by tag.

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
