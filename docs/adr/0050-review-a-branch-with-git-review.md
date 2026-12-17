# tui-ide-ADR-0050: Review a branch against its base with `git-review`

**Status:** Accepted
**Date:** 2026-12-17

## Context

An AI agent usually creates a worktree, commits several changes, and then opens a
PR. The human wants to read the whole change as a reviewer would before that PR
exists. Plain `git diff main` is the wrong tool: a stale local `main` and changes
that landed on `main` after the branch was cut both show up as noise, and the
commit list and diffstat take extra commands.

## Decision

Add `bin/git-review [base] [-- <git diff args>]`, on `$PATH` through
[ADR-0033](0033-repo-scripts-in-bin-on-path.md) and so also `git review`.

1. The base defaults to `origin/HEAD`, then `main`, then `master`; an explicit
   argument overrides it.
2. The remote-tracking `origin/<base>` is preferred over the local branch,
   because a PR diffs against the remote and a worktree's local `main` is
   often stale.
3. The diff is the three-dot range `base...HEAD`, measured from the merge-base.
4. Output is the commit list, the diffstat, then the full diff in git's pager.
   It warns when `base` is ahead of the branch or the tree is dirty.
5. Arguments after `--` go to `git diff` (`--stat`, `--name-only`, a path).

It is read-only and works from a linked worktree.

## Consequences

### Positive

- One command shows exactly what the PR will contain.
- Git's own pager and `diff.external`/delta config apply, so no new dependency.

### Negative

- "Ancestor" means a named base branch. A branch stacked on another feature
  branch needs that branch passed explicitly.

### Neutral

- Uncommitted changes are out of scope by design; the script only warns.

## See Also

- [ADR-0033](0033-repo-scripts-in-bin-on-path.md) — `bin/` on `$PATH`
- [ADR-0040](0040-create-and-open-worktrees-in-git-workspace.md) — worktree creation
