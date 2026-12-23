# tui-ide-ADR-0050: Offer a daily update prompt in zsh

**Status:** Accepted
**Date:** 2026-12-23

## Context

The toolchain and dotfiles only change on a machine when someone runs
`git pull` and `./install.sh` in this repo. Nothing reminds anyone to, so
machines drift behind `origin/main`. oh-my-zsh solves the same problem for
itself with a reminder at shell start, once its last update is old enough.

The prompt has to live in the tracked shell config, which
[ADR-0034](0034-machine-owned-zshrc-sources-tracked-config.md) stows to
`~/.config/zsh/tui-ide.zsh`. That file cannot hold the absolute repo path
(convention 4), and `install.sh` has no record of when it last ran.

## Decision

1. **`install.sh` stamps each successful run.** Its last step touches
   `${XDG_STATE_HOME:-~/.local/state}/tui-ide/last-install`. A run that dies
   earlier under `set -e` leaves the old stamp, so it does not count.
2. **`tui-ide.zsh` checks the stamp at shell start.** In an interactive shell on
   a terminal, a stamp older than `TUI_IDE_UPDATE_DAYS` (default 1) or missing
   prompts `Pull and run it now? [Y/n]`.
3. **Yes (`y`, `Y`, Enter) runs `git pull --ff-only`, then `./install.sh`.** A
   failed pull (diverged or dirty tree) prints a message and skips the install.
   Afterwards the shell says to run `exec zsh` to load the new config.
4. **Anything else snoozes.** `n`, or any other key, touches the stamp so the
   next prompt is a day away.
5. **The repo is found from the stow link.** The file resolves its own symlink
   and walks up to the repo root, so no machine path is tracked. If the resolved
   root has no `install.sh` and `.git`, the check does nothing.
6. **Opt out with `TUI_IDE_UPDATE_PROMPT=0`** in `~/.zshrc.local`.

## Consequences

### Positive

- Machines catch up within a day of opening a shell, with no cron or launchd job.
- Nothing runs unasked: the pull and install wait for a yes.
- A manual `./install.sh` also resets the clock.

### Negative

- Every new shell can prompt, so several panes opened together may each ask
  before the first answer writes the stamp.
- `install.sh` can take a while (`brew bundle`), and it blocks that shell.
- A machine that has never stamped prompts once on first use after this lands.
- The check is skipped when the shell is not interactive, so scripts and
  `zsh -c` never prompt.

### Neutral

- The stamp is local state outside the repo and is never tracked.

## See Also

- [ADR-0034](0034-machine-owned-zshrc-sources-tracked-config.md)
