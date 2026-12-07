---
name: sync-upstream
description: Sync this fork with its sources. Use it to merge new upstream (stuxf) commits, port an unmerged upstream pull request, or cherry-pick commits from joelfischerr's fork.
---

# Sync upstream

The fork's sources, and what has already been taken from each, are recorded under "Fork lineage" in `AGENTS.md`. That **record** is the source of truth for what's in. Commit IDs change on every cherry-pick and on the typstyle pass, so `git log main..fork/main` always lists all of joelfischerr's commits, including ported ones.

## Steps

1. **Fetch.** `git fetch upstream && git fetch fork`. For an upstream PR, also run `git fetch upstream pull/<n>/head:refs/remotes/upstream/pr/<n>`, and confirm on GitHub (`gh pr view` or the PR page) that it's still unmerged. Done when the source ref resolves.

2. **Pick the delta.**
   - Upstream: `git log --oneline main..upstream/main`. If it's empty, report that the fork is in sync and stop.
   - Upstream PR: `git log --oneline upstream/main..upstream/pr/<n>`.
   - joelfischerr: `git log --oneline main..fork/main`, minus the commits the record lists as taken or not taken.

   Done when every incoming commit is named, and every commit left out has a reason.

3. **Branch** off `main`: `chore/sync-upstream`, `feat/upstream-pr-<n>`, or `feat/port-<topic>`.

4. **Bring it in.**
   - Upstream: `git merge --no-ff upstream/main`. Merging keeps a shared base with stuxf, so the next sync only carries new commits.
   - PR or fork commits: `git cherry-pick -x <sha>…`. `-x` records the source commit, and git keeps the original author.

5. **Resolve conflicts.** The rule is **upstream wins**: take upstream's version of shared code, then re-apply the fork's features on top of it (`profile-image` beside the header, `nationality`, en-dash dates). The fork defaults listed in `AGENTS.md` (ragged-right text, the starter template with photo) keep the fork's side. Files only the fork has keep the fork's version: `prek.toml`, `cliff.toml`, `.cliffignore`, the README fork notes, and CHANGELOG `[Unreleased]`. In `typst.toml`, keep both sides' `exclude` entries, and accept upstream's `version`. `just check` requires the import in `template/main.typ` to match that version. Done when `git grep -n '^<<<<<<<'` finds nothing and `git diff --check` is clean.

6. **Format.** Run `just fmt`, because upstream code isn't typstyle-formatted. Commit the result on its own as `style: format upstream changes with typstyle`.

7. **Verify.** Run `just ci`. For each failing visual test, open `tests/<name>/diff/` and match the change to an incoming commit. Run `just update <name>` only for changes that commit intends, and name the commit in your message. Done when `just ci` passes and every regenerated reference is explained.

8. **Write Conventional messages.** git-cliff skips upstream's mostly non-conventional messages, so the fork's messages have to carry the changelog:
   - Merge commit: summarize what the sync brings, e.g. `feat: merge upstream v0.2.11 (link prefixes for dblp and codeberg)`.
   - Cherry-picks: reword each one (`git commit --amend`) and keep its `(cherry picked from …)` line.

9. **Update the record.** In `AGENTS.md` "Fork lineage", add each ported commit or PR to "Taken" and each deliberately skipped one to "Not taken". Done when every commit from step 2 appears in one of the two lists.

10. **Hand off.** Ask before pushing, then open a PR into `main`.
