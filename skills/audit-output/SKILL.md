---
name: audit-output
description: "Puts every audit's artifacts in a specialized type folder under <docs-root>/audits/{audit_type}/{YYYY-MM-DD}_{audit-name}/ (for example ui/, security/, seo/, or code/, with a kebab-case audit name), one folder per run, with unrestricted contents. Use when running, saving, or delegating any audit (UI, security, SEO, code, performance, accessibility, privacy, dependency, content, design, or any other kind), when asked where audit results should go or how to organize audit trails, or when reorganizing scattered audit folders, *-audit/ directories, or dated audit files into one structure. Covers choosing the specialized audit_type folder, dating and naming the run folder, overriding producer tools that default to their own output directory, moving old folders with git mv, fixing path references and relative links, and verifying the move."
---

# Audit output organization

Give every audit one predictable home so audit trails stay organized as
audits accumulate: one folder per run, grouped by audit type, with anything
the audit produces kept next to its conclusions.

```
<docs-root>/audits/{audit_type}/{YYYY-MM-DD}_{audit-name}/
```

For example, `docs/audits/ui/2026-12-14_blade-component-consistency/` or
`docs/audits/code/2026-11-27_cloudflare-cache-hit-ratio/`.

The default docs root is `docs/`. If a project keeps documentation somewhere
else, use `<docs-root>/audits/` consistently instead. If no docs folder
exists yet, create `docs/audits/`.

This skill is project-neutral about stack and hosting, but it does name
preferred specialized type folders (`ui`, `security`, `seo`, `code`, and
similar short names) so different audit kinds never pile into one generic
folder or splinter into synonyms for the same kind. Project-specific extra
type names belong in that project's `docs/audits/README.md`, not here.

## The convention

- `{audit_type}` is a short, specialized, kebab-case folder naming the kind
  of audit. Prefer the established specialized folders `ui`, `security`,
  `seo`, and `code` when they fit (see "Choosing the audit_type"). Other
  kinds follow the same pattern, for example `performance`, `accessibility`,
  `privacy`, `dependencies`, or `content`. Do not use a generic folder such
  as `general` or `misc` for a kind that has a specialized folder.
- `{YYYY-MM-DD}` is the date the audit ran (the day its artifacts were
  generated), in ISO format. State the data window the audit covers inside
  the report when it differs from the run date.
- `{audit-name}` is a short, kebab-case name for this specific audit (see
  "Naming the audit" below), joined to the date by a single underscore.
  Lowercase `a-z`, `0-9`, and single hyphens only: no leading or trailing
  hyphen, no doubled hyphens, and no underscores inside the name (the
  underscore after the date is the only one).
- One folder per run. A second, different audit of the same type on the
  same day gets its own folder with its own `{audit-name}`. Reusing the
  same `{YYYY-MM-DD}_{audit-name}` folder is for continuing or resuming
  that same audit, not for a new one. Never create `run-2`, `v2`, or other
  numbered suffixed siblings; pick a distinct audit name instead.
- Run folders created before the `_{audit-name}` suffix existed may keep
  a date-only `{YYYY-MM-DD}` name. Those are legacy-valid historical
  records: do not rename them just to match the new pattern. The lint
  script warns about them; new runs must use the full pattern.
- A run folder can contain anything the audit produces: the report,
  machine-readable findings, raw crawls and exports, screenshots, CSVs,
  scratch scripts, probe tools, and subagent outputs. There is no required
  file set. Keep evidence next to the conclusions that cite it.
- File names inside a run folder are the agent's choice. Prefer clear names
  (`REPORT.md`, `findings.json`, `raw/`, `screenshots/`) and keep original
  names when moving existing files.

## Choosing the audit_type

Use a specialized folder for the kind of audit, not one catch-all folder.
Prefer these exact folder names when they fit:

- `ui/` for UI audits: visual design, layout, responsive behavior,
  interface presentation, and design-guideline reviews, including
  screenshots and before-and-after checks.
- `security/` for security audits: vulnerability reviews, penetration
  tests, and security configuration checks.
- `seo/` for SEO audits: technical SEO, indexation, sitemaps, content
  visibility, and AI-search (GEO) checks.
- `code/` for code audits: code quality, architecture, implementation
  reviews, and related static analysis.

Use those exact names instead of inventing synonyms for the same kind, such
as `design-audit/` or `frontend-audit/` for a UI audit, `security-audit/`
for a security audit, or `seo-audit/` for an SEO audit. For a genuinely new
kind with no specialized folder yet, pick a short singular kebab-case name
in the same pattern (for example `performance`, `accessibility`, `privacy`,
`dependencies`, or `content`) and record it in `docs/audits/README.md`.

- Reuse an existing type folder under `docs/audits/` when the new audit is
  the same kind. Only invent a type for a genuinely new kind of audit.
- Keep types singular and descriptive. Drop redundant words: the parent
  folder already says "audits", so prefer `seo` over `seo-audit` and
  `security` over `security-audits`.
- Never put dates, run numbers, branch names, or host names in the type.
- If torn between two existing types, pick the one whose previous runs you
  would compare this audit against. Chronology lives in the run folder's
  date prefix.

## Dating and naming the run

Use the day the audit was performed: `date +%F` on Linux or macOS.

### Naming the audit (`{audit-name}`)

Pick the name before creating the folder. It names the subject or scope of
this one audit, in kebab-case:

- `blade-component-consistency`, `cloudflare-cache-hit-ratio`,
  `homepage-seo`, `nsfw-catalog-deep-dive`.
- Keep it short but specific enough that two audits of the same type on
  the same day would never collide on the same name.
- Describe the subject, not the mechanics: prefer
  `2026-12-14_blade-component-consistency` over a name repeating the type
  (`ui-audit`), the date, or the run (`run-1`, `final`, `v2`).
- Convert spaces and capitals away: `Homepage SEO` becomes `homepage-seo`,
  never `Homepage_SEO` or `homepage_seo`.

When reorganizing old audits whose date is unclear, infer it in this order:

1. The report date stated inside the audit files.
2. The date in the old folder or file name.
3. The first-commit date in git history
   (`git log --follow --format=%ad --date=short -- <path> | tail -1`).
4. Today, with a note in the index that the date was inferred.

## Writing a new audit

1. List `docs/audits/` and reuse the type folder if the kind already
   exists. Prefer the specialized folders `ui`, `security`, `seo`, or
   `code` when one fits, creating that folder if it does not exist yet.
2. Pick the kebab-case `{audit-name}` for this audit (see "Naming the
   audit"), then create the run folder:
   `mkdir -p docs/audits/{audit_type}/$(date +%F)_{audit-name}`
   For example: `mkdir -p docs/audits/seo/2026-12-15_homepage-seo`.
3. Pass that folder as the explicit output directory to whatever produces
   the audit (see "Producer-tool defaults" below), then write all artifacts
   there.
4. Update the index: add the run to `docs/audits/README.md` and to the
   type folder's `README.md` if one exists. Create `docs/audits/README.md`
   on the first audit in a project (see "Index files").

## Check an audits tree

```bash
bash .agents/skills/audit-output/scripts/audit-lint.sh docs/audits
```

Exit code points to structural problems, not to the quality of the audits:

- `0`: no structural errors. Warnings may exist.
- `1`: at least one structural error.

It checks that type folders are kebab-case, that run folders are
`YYYY-MM-DD_{audit-name}` with a kebab-case audit name, and warns about
stray `*-audit/` folders beside the audits root, type folders with no
runs, and a missing audits index. Legacy date-only `{YYYY-MM-DD}` run
folders (created before the audit-name suffix) are accepted with a
warning, not an error, so historical trees stay green. Run it after
adding a run or reorganizing old folders. It assumes the
`<docs-root>/audits/{audit_type}/{YYYY-MM-DD}_{audit-name}/` layout; pass
another audits root as the first argument for a different docs root.

## Index files

Optional but recommended once a project has more than one run:

- `docs/audits/README.md`: the convention in a few lines, plus a table of
  types, their run dates, and links to their indexes.
- `docs/audits/{audit_type}/README.md`: a short table of that type's runs
  with one-line headlines, linking into each run folder
  (`{YYYY-MM-DD}_{audit-name}/`).

Indexes live at the type level, not inside run folders. A run's own report
index (`README.md`, `REPORT.md`, or similar) lives inside its run folder.

## Point-in-time records

- Audits are snapshots. Do not rewrite a finished audit's findings after
  the fact. If a number was wrong, record the correction in the next run
  and state which run it supersedes.
- Exception: a living audit that tracks remediation status (a checklist,
  a `STATUS.md`, or a `findings.json` with per-finding statuses) updates
  its own status files in place, under its own rules. Keep finding text
  and finding IDs stable when doing so.

## Secrets and sensitive evidence

Audits often quote vulnerable configuration, internal URLs, raw request
payloads, or worse. Before tracking a run folder in version control:

- Scan the artifacts for credentials, private keys, tokens, and personal
  data. Redact them, or keep scratch evidence containing them out of git
  (for example via `.gitignore`) while keeping the report's conclusions.
- If the repository is public or widely shared, flag sensitive evidence
  to the owner before committing it.

## Producer-tool defaults

Audit-producing tools and skills often default to their own output
locations (a `{domain}-audit/` folder, a home-directory run folder, a
cache directory). Do not edit those tools or upstream skill files to
change this; updates overwrite such edits. Instead, override at call time:

- Pass the run folder as the explicit output directory argument when
  invoking the tool or delegating to subagents (for example
  `output_dir=docs/audits/ui/{YYYY-MM-DD}_{audit-name}` for a UI audit,
  `output_dir=docs/audits/security/{YYYY-MM-DD}_{audit-name}` for a
  security audit, `output_dir=docs/audits/seo/{YYYY-MM-DD}_{audit-name}`
  for an SEO audit, or
  `output_dir=docs/audits/code/{YYYY-MM-DD}_{audit-name}` for a code
  audit, each with its own kebab-case audit name).
- Use the tool's output flag (`--out`, `--output-dir`, or equivalent) when
  it has one.
- If a project has an always-loaded instructions file (`AGENTS.md`,
  `CLAUDE.md`, or equivalent), record the convention there in one line
  pointing at `docs/audits/README.md`, so every agent applies it without
  needing to load this skill.

## Reorganizing existing scattered audits

Use this when a project already has audit folders or dated audit files
spread across top-level folders such as `ui-audit/`, `code-audits/`,
`security-audit/`, `seo-audit/`, or loose dated files at the docs root.
Map each one into its specialized folder (`ui/`, `code/`, `security/`,
`seo/`, and so on) under the type, date, and audit-name rules above,
giving each run its own `{YYYY-MM-DD}_{audit-name}` folder. Existing
date-only `{YYYY-MM-DD}` folders already under `<docs-root>/audits/` are
legacy-valid; leave them in place unless the reorganization explicitly
renames them (and then fix every reference as below).

1. **Inventory first.** List the docs tree and every path whose name
   suggests an audit (contains `audit`, or is a dated snapshot/report
   series). Record a file count per folder before moving anything.
2. **Classify each candidate.** Move standalone audit trails. Leave in
   place: files that are inputs of another system (fixtures, seeds,
   migration tooling kept beside its code), generated copies and caches
   that regenerate, and the audit tools or skills themselves (only their
   outputs move). When classification is genuinely ambiguous, ask the
   owner and show the proposed mapping table.
3. **Map before moving.** Write the old path to new path table using the
   type, date, and audit-name rules above. Keep original file names.
4. **Move with history.** Create target directories, then `git mv` tracked
   files (batch by folder and verify after each batch); plain `mv` for
   untracked files. Remove folders left empty afterwards.
5. **Fix references.**
   - Update repo-relative path strings (`docs/<old>/...`) everywhere they
     appear in text: documentation, plans, decision records, skills,
     code constants and glob defaults, `findings.json` index fields, and
     editor workspace files. Apply longest prefixes first so specific
     file mappings win over generic folder mappings.
   - Fix relative markdown links by resolving each link against the old
     location, mapping the target, and recomputing the relative path from
     the new location. Links inside the same run folder stay unchanged;
     links escaping the run tree gain or lose `../` segments as the depth
     changes. Only rewrite links whose source or target actually moved,
     to avoid normalization churn across the whole repository.
6. **Update discovery tooling.** Anything that finds audits by path or
   glob (status commands, dashboards, sync scripts) must point at the new
   layout, along with its tests or fixtures if they hardcode old paths.
7. **Verify.**
   - File count after the move equals the count before, plus any new
     index files.
   - Grepping for the old path prefixes returns nothing outside vendor,
     generated, and `.git` directories.
   - A relative-link check over the moved folders and their referrers
     shows no new breakage. Report pre-existing broken links separately;
     do not silently rewrite unrelated files to fix them.
   - Run the narrowest affected tests, and smoke-check any command whose
     default audit path changed.
   - Run `scripts/audit-lint.sh` on the audits tree (see "Check an audits
     tree").

## Maintenance

- The canonical copy of this skill lives in `skills/audit-output/` in the
  agent-skills repository and installs into a project as
  `.agents/skills/audit-output/` (or `~/.agents/skills/audit-output/` with
  `-g`). Edit the canonical copy, not an installed one; consumers update
  with `npx skills update`.
- Keep every path this skill needs inside its own directory, so the skills
  CLI installs it as one unit.
- Keep the preferred specialized folder names (`ui`, `security`, `seo`,
  `code`) in this skill. When a project adopts additional specific audit
  types, record those in that project's `docs/audits/README.md`, not here.
