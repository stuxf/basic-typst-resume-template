# AGENTS.md

Guidance for coding agents working in this repository.

## What this is

A Typst package (`basic-resume`, see `typst.toml`) that provides an ATS-friendly resume template. The minimum supported compiler is Typst 0.13.0 (`compiler` in typst.toml). Code must also compile warning-free on the latest Typst.

## Fork lineage

This repo (`origin` = Lxxrs/basic-typst-resume-template) builds on two others:

- **`upstream` = [stuxf/basic-typst-resume-template](https://github.com/stuxf/basic-typst-resume-template).** The fork follows it as closely as possible and merges it in rather than rebasing.
- **`fork` = [joelfischerr/basic-typst-resume-template](https://github.com/joelfischerr/basic-typst-resume-template).** Selected commits get cherry-picked. Taken: the auto-formatter pass, the en dash for date ranges, the vertical header with `profile-image` and `nationality` (the vertical header was later removed; `profile-image` now goes beside the horizontal header), the spaced en dash. Not taken: "Prepare for standalone package", "Update to v0.2.11".
- **Unmerged upstream PRs** get ported selectively. Taken: #40 (en dash, through joelfischerr's commits), #46 (`link-color`; the fork defaults it to `""`, which falls back to `accent-color`, where #46 defaults to blue), #45 (contact fields and username shortcuts only, rebuilt without `scienceicons`; icons are planned as bundled SVGs, see fork issue #15).

These Taken / Not taken lists are the record of what the fork already contains. Commit IDs change on cherry-pick, so git alone can't tell. To sync or port anything, use the `sync-upstream` skill (`skills/sync-upstream/`).

Keep fork-specific changes additive and in upstream's style and parameter conventions, so they survive the next merge.

The fork deliberately differs from upstream in a few defaults. These win over upstream in a merge: `justify: false` (upstream justifies), and a starter template that shows the profile photo. The fork also has a single, horizontal header: it dropped joelfischerr's vertical header on purpose, so don't port it back.

## Commands

`just --list` shows every recipe with a one-line description. Requirements: `just`, `typst`, Tytanic (`tt`) 0.4.1, `prek`, `cargo` (prek builds the pinned typstyle with it), Python 3.11+, poppler (`pdftotext`). Things the recipe list doesn't say:

- `just test <name>` runs one test. The name is the directory under `tests/`.
- `just update [name]` regenerates reference PNGs. Run it only for layout changes you've confirmed are intended.
- `just check` fails on any compiler warning. `TYPST=/path/to/typst` selects the compiler.
- Install with `just install` and import `@local/basic-resume:<ver>`. `just install-preview` overwrites the official `@preview/basic-resume` of the same version for every local project.
- typstyle is pinned through `rev` in `prek.toml` (`typstyle-rs/pre-commit-typstyle`, whose tags match typstyle versions) and runs at 120 columns, Tinymist's default width. Keep it on the latest release with `just update-hooks`.
- `just publish` is upstream's release script and submits from stuxf's registry fork. Publishing waits until this fork has its own package name.

## Agent skills

`skills-lock.json` records every skill. `npx skills install` installs them into `.agents/skills/` and links them into `.claude/skills/`. Both folders are gitignored, so run it after cloning. This repo's own skills live in `skills/<name>/`, which is the source the lockfile points to. Edit them there, then run `just update-skill <name>` so the installed copy and the lockfile pick up the change.

## Architecture

- `src/lib.typ` is the package entrypoint. It only re-exports a named list from `src/resume.typ`. **A new public function must be added to that import list**, or package users can't see it.
- `src/resume.typ` holds everything:
  - `resume(...)` is the `#show: resume.with(...)` template. It sets page and text, builds the header, and styles `==` headings (small caps + rule). The level-1 heading is the author name.
  - The header: name, an optional job title, then one `|`-joined contact line, plus an optional circular photo on the right, sized via `measure()` to match the text block's height. An assertion enforces that `profile-image` is `bytes`.
  - `contact-item` renders each optional contact field. An empty string `""` means "omit". Every optional parameter in this package uses the `""`-means-absent convention, not `none` (except `profile-image`).
  - `web-url` prefixes `https://` unless the value already has a scheme. It is used for github/linkedin/site/project/certificate URLs.
  - `dates-helper` joins dates with `$dash.en$` plus spaces. Text ligatures are disabled for ATS parsing, so `--` would not become a dash. If `start-date` is omitted, it shows only `end-date`.
- `src/assets/icons/` holds the contact icons as SVG files (Font Awesome Free, and dblp from Simple Icons), drawn in the link color. They replaced the `scienceicons` dependency. The package has no external dependencies; keep it that way.
- `template/main.typ` is the starter that `typst init` copies. It imports `@preview/basic-resume:<version>` (not a relative path), and `scripts/check` fails if that version doesn't match typst.toml.

## Tests (Tytanic, `tests/<name>/test.typ`)

- Tests import `../../src/lib.typ` directly.
- Directories with `ref/1.png` are visual-regression tests compared at 144 ppi, max-delta 1, zero deviations. Directories without `ref/` are compile-only.
- The photo tests and `template/` use a committed placeholder `profile.jpg`. It ships with the package template on purpose.
- Reference PNGs must come from Tytanic 0.4.1 (`just update`). PNGs exported by other tools (e.g. an editor preview) differ in anti-aliasing and fail at max-delta 1.
- `tests/ats/` holds the ATS snapshots: the text `pdftotext` extracts from the packaged template and from every visual test, in reading order (`<name>.raw.txt`) and with `-layout` (`<name>.layout.txt`), plus the link targets from `pdfinfo -url` (`<name>.links.txt`), which hold the full addresses where the visible text drops `https://` or shows only a username. `just ats` compares them. A diff means the text an ATS reads changed. Run `just ats-update` only for intended changes, and read the diff for reordered or garbled text. A new visual test needs `just ats-update` once. The same run fails on private-use, unassigned or ligature characters in the text, on fonts that `pdffonts` reports as not embedded or without a Unicode map, and when the template's text with contact icons differs from its text with `contact-icons: false`, apart from line breaks. Icons leave gaps that make pdftotext split a line (at about 1em), so `contact-icon` in `src/resume.typ` bridges each one with an invisible "|"; keep that budget in mind when changing icon sizes or spacing.
- CI (`.github/workflows/tests.yml`) runs `scripts/check` on Typst 0.13.0 and the latest Typst, and runs Tytanic 0.4.1, which embeds Typst 0.15.1. Reference images are tied to that renderer.
- `.github/workflows/ats.yml` runs `scripts/ats` with Typst 0.15.1 and Ubuntu's poppler. The snapshots collapse runs of spaces, so poppler versions that pad columns differently still match.

## Releasing

Packaging (`scripts/package`) copies the working tree minus typst.toml's `exclude` list, including uncommitted files, and aborts on symlinks. That's why the agent and editor tooling (`.agents/`, `.claude/`, `.vscode/`, `AGENTS.md`, `CLAUDE.md`, …) and the hook and changelog configs are in `exclude`. Add every new dev-only file there too. The package contains exactly: typst.toml, README, LICENSE, CHANGELOG, thumbnail, `src/`, `template/`. An in-tree output dir must be excluded (use `out`).

On a version bump, update all of these together: `typst.toml` `version`, the import in `template/main.typ`, the README version line and Quick Start import, and a CHANGELOG.md `## [v<version>]` section. Then run `just assets`, so the thumbnail and README examples show the released template. Between releases, `assets.yml` re-renders them after every push to main that touches `src/`, `template/` or typst.toml, and collects the results in one open PR (`chore/refresh-example-assets`). Merge that PR instead of running `just assets` when it's open. Don't commit re-rendered assets in feature branches. Pushing a `v*` tag runs `release.yml`, which checks that the tag matches typst.toml.

git-cliff generates CHANGELOG.md from the commit messages (see "Commit messages"). `.cliffignore` lists older upstream commits that git-cliff must skip. The hand-written `[Unreleased]` notes predate this and get folded into the first generated release. The fork will publish under its own name later. Until then, the package name and version stay as they are.

## Commit messages

Commits follow Conventional Commits. The prek commit-msg hook checks only the format, so choose the type yourself: before every commit, walk this list against the diff and take the first match.

1. `fix`: corrects broken behaviour anywhere, in the package or in the tooling (a script, workflow or hook that misbehaved). Broken means `fix`, whichever folder it's in.
2. `feat`: a new capability for package users (a parameter, function or layout).
3. `refactor`, `perf`, `style`: package code changes that keep the output the same.
4. `test`: tests and reference images only.
5. `docs`: README, AGENTS.md, skills, code comments, re-rendered example assets.
6. `build`: packaging and release machinery (`scripts/`, typst.toml, Justfile, hook and tool pins).
7. `ci`: `.github/workflows/`.
8. `chore`: maintenance nothing above covers (editor and git config).

Mark a breaking change to the package API with `!` (`feat!:`). Scope tooling changes with the tool's name (`fix(assets):`), so package users can tell them apart in the changelog. A commit that needs two types is two commits.

The type decides where package users read about the change. git-cliff gives feat, fix, docs, refactor, perf, style and test their own changelog sections and collects build, ci and chore under Miscellaneous Tasks.

## External docs

Fetch these when you need a tool's details:

- Typst language and standard library: <https://typst.app/docs/>
- Typst Universe package rules (name, manifest, template): <https://github.com/typst/packages/blob/main/docs/README.md>
- Tytanic (tests, `tt`): <https://typst-community.github.io/tytanic/>
- typstyle: <https://typstyle-rs.github.io/typstyle/>
- git-cliff: <https://git-cliff.org/docs/>
- just: <https://just.systems/man/en/>
- prek: <https://prek.j178.dev/llms.txt> (an index of its docs, written for agents)

## Local notes

`docs/codebase/` is uncommitted and may be missing. When it's present, read it before larger changes. It contains STACK, STRUCTURE, ARCHITECTURE, CONVENTIONS, INTEGRATIONS, TESTING, and CONCERNS (known breakages and open questions).
