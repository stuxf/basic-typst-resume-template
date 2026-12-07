root := justfile_directory()

export TYPST_ROOT := root

[private]
default:
	@just --list --unsorted

# run visual regression tests with Tytanic 0.4.1
test *args:
	tt run --warnings promote --no-fail-fast {{ args }}

# compile the packaged template with the installed Typst, rejecting warnings
check:
	./scripts/check

# update visual references after reviewing intentional layout changes
update *args:
	tt update --warnings promote --no-fail-fast {{ args }}

# package the library into the specified destination folder
package target:
  ./scripts/package "{{target}}"

# format all Typst files with the hook's pinned typstyle (see prek.toml)
fmt:
  prek run typstyle --all-files

# install the prek git hooks (pre-commit, commit-msg, pre-push)
hooks:
  prek install

# move hook repos (typstyle, conventional-pre-commit) to their latest release tags
update-hooks:
  prek update

# reinstall one of this repo's own skills after editing it in skills/<name>/
update-skill name:
  npx -y skills add ./skills --skill "{{name}}" -y
  npx -y skills install -y

# compare the text pdftotext extracts (what an ATS reads) with the snapshots in tests/ats/
ats:
  ./scripts/ats

# rewrite the ATS text snapshots after reviewing an intended text change
ats-update:
  ./scripts/ats --update

# render thumbnail.png and the example-resume PDF/SVGs from the packaged template
assets:
  ./scripts/assets

# preview changelog entries for the Conventional Commits since the last release
changelog:
  git cliff --unreleased

# prepend the release section for VERSION (e.g. 0.2.11) to CHANGELOG.md
changelog-release version:
  git cliff --unreleased --tag "v{{version}}" --prepend CHANGELOG.md

# tag the committed release and submit it to Typst Universe using local Git/gh login
publish *args:
  ./scripts/publish {{args}}

# install the library with the "@local" prefix
install: (package "@local")

# install the library with the "@preview" prefix (for pre-release testing)
install-preview: (package "@preview")

[private]
remove target:
  ./scripts/uninstall "{{target}}"

# uninstalls the library from the "@local" prefix
uninstall: (remove "@local")

# uninstalls the library from the "@preview" prefix (for pre-release testing)
uninstall-preview: (remove "@preview")

# run visual regression, ATS text and packaged template compatibility checks
ci: test ats check
