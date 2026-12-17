# Architecture

TUI IDE is a cross-platform development environment. One repo configures the
interactive surface on macOS and Linux and the clients that reach an always-on
host.

## Goals

- One command bootstraps a new machine.
- The same shell, multiplexer, and editor on macOS and Linux.
- Dotfiles are portable, with machine-specific values kept out of git.
- A clean path to an always-on host without coupling the client repo to it.

## Non-Goals

- Provisioning the always-on host. That lives in `automations`.
- Knowledge management. That lives in `second-brain`.

## System View

```mermaid
flowchart TB
    subgraph Workstation["Workstation (macOS or Linux) - this repo"]
        Term["Terminal: iTerm2 (macOS)"]
        Shell["zsh + oh-my-zsh"]
        Mux["herdr"]
        Edit["Neovim"]
        Tools["mosh, git, git-lfs, gh, ansible, devcontainer, opencode, claude-code, ripgrep, lazygit, terraform, go-task, k9s, helm, awscli, gcloud"]
    end

    subgraph Remote["Always-on host - automations repo"]
        TSNet["Tailscale + sshd + mosh-server"]
        Hmux["herdr server"]
        Agent["opencode TUI"]
    end

    IOS["iPhone: Moshi"]

    Term --> Shell --> Mux
    Mux --> Edit
    Mux --> TSNet
    Tools --> TSNet
    IOS --> TSNet
    TSNet --> Hmux
    Hmux --> Agent
```

## Components

| Component | Role | Notes |
|-----------|------|-------|
| iTerm2 | macOS terminal | Clickable custom URL schemes (obsidian://, onepassword://); prefs tracked in-repo |
| Moshi | iOS terminal | Mosh-native, herdr-integrated; Blink is the fallback |
| zsh + oh-my-zsh | Shell | Portable across macOS and Linux |
| herdr | Multiplexer | Server-side sessions; UI theme follows the terminal palette |
| Neovim | Editor | Human editing surface; agent lives in the opencode TUI. `$EDITOR`, and `vi` by alias |
| devcontainer | Dev Containers CLI | Installed for projects that want their build in a container. No repo wiring yet |
| Claude Code | Agent CLI | Alternate agent surface; plain binary on `$PATH` since ADR-0031; user settings merged from a tracked template, hooks left local except a toolsmith nudge hook appended by `install.sh` and a stowed global `CLAUDE.md` ([ADR-0049](adr/0049-stow-global-claude-md-and-a-toolsmith-nudge-hook.md)); herdr integration ensured by `install.sh` and launched under `caffeinate -i` on macOS ([ADR-0043](adr/0043-ensure-herdr-integration-and-caffeinate-claude.md)) |
| opencode | Agent CLI | Primary agent surface, plain binary on `$PATH` since ADR-0031, its TUI launch wrapped in `caffeinate -i` on macOS ([ADR-0039](adr/0039-caffeinate-the-opencode-tui.md)); on the 2.x line from `anomalyco/tap` ([ADR-0032](adr/0032-track-the-opencode-2.x-line.md)); a custom provider must name its runtime package on 2.x |
| opencode plugins | herdr worktree integration | The tracked `herdr-worktree-open.js` is stowed into `~/.config/opencode/plugins/` and opens opencode-created worktrees in herdr's sidebar ([ADR-0036](adr/0036-stow-the-herdr-worktree-open-plugin.md)) |
| mosh | Transport | Interactive sessions over the tailnet; OpenSSH for files |
| Homebrew | Package manager | Same toolchain on macOS and Linuxbrew |
| GNU Stow | Dotfile manager | `dotfiles/<pkg>` symlinked into `$HOME` |
| Device-local config | Tracked rc/gitconfig | A file a tool rewrites in place is machine-owned; the tracked config is stowed beside it and the machine file includes or sources it (zsh `~/.config/zsh/tui-ide.zsh`, git `~/.config/git/tui-ide.gitconfig`) ([ADR-0035](adr/0035-machine-owned-config-includes-tracked-config.md)) |
| LazyGit | Git client | TUI launched from Neovim with `<leader>gg` |
| Terraform, Ansible, gcloud | Cloud & IaC | Provisioning and config management against GCP |
| render-markdown.nvim | Markdown renderer | In-buffer Obsidian-style rendering, `obsidian` preset |
| obsidian.nvim | Vault manager | Wikilinks, quick switch, new notes; UI disabled. Optional: loaded only when the local overlay names a workspace that exists on disk |
| claudecode.nvim | Claude Code IDE bridge | Serves the IDE protocol so `claude` sees the selection and opens diffs in Neovim; opens `claude` in a side split with `<leader>ac`; `<leader>a` keys ([ADR-0046](adr/0046-add-claudecode-nvim.md)) |
| kubectl.nvim | Kubernetes browser | k9s-style resource, log, and manifest buffers inside Neovim; `<leader>kk` toggles it in a tab; `<leader>k` keys ([ADR-0048](adr/0048-add-kubectl-nvim.md)) |
| mini.map | Minimap | Floating buffer overview on the right, `<leader>vm`; search and diagnostic highlights |
| `bin/` | Repo helper scripts | Tracked scripts (`git-cleanup`, `git-workspace`, `check-models`, `mac-vps`, ...) put on `$PATH` by `install.sh` through a generated `~/.zshrc.local` overlay ([ADR-0033](adr/0033-repo-scripts-in-bin-on-path.md), [ADR-0037](adr/0037-check-models-tool-and-skill.md), [ADR-0038](adr/0038-remove-merged-worktrees-in-git-cleanup.md), [ADR-0040](adr/0040-create-and-open-worktrees-in-git-workspace.md), [ADR-0042](adr/0042-check-remote-login-in-mac-vps.md)) |

## Cross-Machine Model

- **Toolchain:** one `Brewfile` for macOS and Linuxbrew; casks isolated in
  `Brewfile.macos`; apt fallback for Linux without Homebrew. Tools the
  distribution does not package install from upstream instead: herdr from
  `herdr.dev`, LazyGit from its GitHub release tarball into `$HOME/.local/bin`,
  and Claude Code from its official installer. Each is skipped when the binary
  is already present.
- **Dotfiles:** Stow packages map directly onto `$HOME`. Adding a package means
  adding a directory under `dotfiles/` and listing it in `install.sh`. Stow
  runs with `--no-folding` so apps that rewrite their config in place never
  write into the repo tree; a *file* such an app rewrites is machine-owned
  instead ([ADR-0035](adr/0035-machine-owned-config-includes-tracked-config.md)).
  The backup step resolves each target with
  `realpath` and skips anything inside the repo, so a leftover directory fold
  can never make `install.sh` move a tracked file out of the tree.
- **Device-local config:** a file a tool rewrites in place (Aikido, brew, nvm,
  gcloud, ...) is machine-owned, and the tracked config is stowed beside it and
  included or sourced by the machine file. Applied to zsh (tracked
  `dotfiles/zsh/.config/zsh/tui-ide.zsh` sourced by `~/.zshrc`,
  [ADR-0034](adr/0034-machine-owned-zshrc-sources-tracked-config.md)) and git
  (tracked `dotfiles/git/.config/git/tui-ide.gitconfig` included by
  `~/.gitconfig`). [ADR-0035](adr/0035-machine-owned-config-includes-tracked-config.md)
  states the rule and the fallbacks.
- **Overlays:** machine-specific values live in `*.local` files that are
  git-ignored. `dotfiles/git/.config/git/tui-ide.gitconfig` includes
  `~/.gitconfig.local`, which holds identity and the 1Password SSH signing agent
  path.
- **Repo scripts:** `bin/` at the repo root holds tracked helper scripts
  (`git-cleanup`, `git-workspace`, `check-models`, `mac-vps`). `git-workspace` creates or
  focuses linked worktrees in Herdr and OpenCode ([ADR-0040](adr/0040-create-and-open-worktrees-in-git-workspace.md)).
  `git-cleanup` brings a checkout in sync with
  the remote, prunes clean merged/gone worktrees and their Herdr workspaces, and
  deletes stale local branches ([ADR-0038](adr/0038-remove-merged-worktrees-in-git-cleanup.md)).
  `git-review` shows a branch's commits, diffstat, and diff against its base from
  the merge-base, before a PR is opened ([ADR-0050](adr/0050-review-a-branch-with-git-review.md)).
  `mac-vps` toggles this Mac between laptop and VPS modes — never-sleep power
  settings, with Remote Login checked but never toggled, and the manual
  System Settings path reported when it is off — so it stays reachable over
  Tailscale while away, and `mac-vps status` reports the reachability picture
  without privileges ([ADR-0042](adr/0042-check-remote-login-in-mac-vps.md)).
  `install.sh` puts it on `$PATH` by seeding a generated `~/.zshrc.local`, which
  the tracked shell config sources, so the machine-specific repo path stays
  untracked. `~/bin` is left for machine-local scripts
  ([ADR-0033](adr/0033-repo-scripts-in-bin-on-path.md)).
- **Secrets:** the 1Password CLI (`op`) provides credentials. No secret is ever
  committed. The agent CLIs run as the user with no boundary since
  [ADR-0031](adr/0031-retire-the-nono-sandbox.md) retired nono, so `~/.ssh`,
  `~/.aws`, `~/.config/gcloud`, `~/.config/gh`, and the shell configs are all
  reachable from a session; the tracked Claude template likewise keeps Claude's
  own sandbox off.
- **Agents:** `opencode` and `claude` are plain binaries on `$PATH`. Each agent
  is the pane's foreground process, which is what herdr reads to identify it in
  the agents view, so no wrapper hint is needed. On macOS tracked zsh functions
  launch the opencode TUI and claude under `caffeinate -i`, keeping the Mac awake
  while an agent runs; `caffeinate` execs the binary in place, so the foreground
  process keeps its name, and server subcommands run unwrapped
  ([ADR-0039](adr/0039-caffeinate-the-opencode-tui.md), [ADR-0043](adr/0043-ensure-herdr-integration-and-caffeinate-claude.md)).
  `install.sh` ensures herdr's lifecycle integrations for both agents are installed
  ([ADR-0043](adr/0043-ensure-herdr-integration-and-caffeinate-claude.md)).
  The nono sandbox, its profile
  derivation, its pack pin, and its `HERDR_AGENT` label are all retired
  ([ADR-0031](adr/0031-retire-the-nono-sandbox.md));
  `uninstall-nono-supacode.sh` at the repo root cleans machines provisioned
  before the retirement.
- **iTerm2 (macOS):** `com.googlecode.iterm2.plist` lives in the repo at
  `dotfiles/iterm2/.config/iterm2/AppSupport/`. `install.sh` enables iTerm2's
  custom preferences folder with `defaults write` when iTerm2 is quit, so GUI
  changes land in the working tree. It is not stowed.
- **Colors:** the iTerm2 preset ("Warm Burnout Dark") is the source of truth for
  the terminal, and herdr renders from it with `theme.name = "terminal"`.
  opencode instead names the tracked `themes/warm-burnout.json`, `theme =
  "warm-burnout"`: `system` inherits the
  terminal palette, which leaves nothing to inherit under `opencode serve` on
  the always-on host, and the fallback is silent. The two are kept in step by
  hand rather than by derivation. opencode's file is machine-local, so
  `install.sh` seeds the one the installed version reads from a tracked example
  rather than stowing it
  ([ADR-0026](adr/0026-seed-the-client-config-the-installed-version-reads.md)).
  Claude Code likewise selects a tracked custom theme,
  `custom:warm-burnout-dark`, seeded copy-once into `~/.claude/themes/`
  ([ADR-0044](adr/0044-seed-a-warm-burnout-claude-code-theme.md)).
- **toolsmith:** `install.sh` installs the toolsmith Claude Code plugin. Its tools
  repo is a separate git repo cloned to `~/github.com/jkamenik/toolsmith-tools`
  and linked at `~/.local/share/toolsmith/tools`, so tools built on one machine
  reach the others without a manual push: a tracked `post-commit` hook
  (`dotfiles/toolsmith/post-commit`, installed into the clone by `install.sh`)
  pushes in the background after each commit, `install.sh` sets repo-local
  `commit.gpgsign=false` so unattended commits are not blocked by signing, and
  fast-forwards a
  clean clone
  ([ADR-0047](adr/0047-install-toolsmith-and-sync-its-tools-repo.md)).
- **Claude Code status line:** the stowed `~/.claude/statusline.sh` shows the
  model and effort, context use, and the claude.ai 5-hour and 7-day usage
  limits; the settings template points `statusLine` at it
  ([ADR-0045](adr/0045-stow-a-claude-code-status-line.md)).
- **Global agent rules:** opencode reads `~/.config/opencode/AGENTS.md` for every
  session. It is portable — no machine-local values — so it is tracked in its own
  package, `dotfiles/opencode-agents/`, and stowed as a link rather than seeded
  from an example, which keeps one source of truth with no copy-once drift
  ([ADR-0030](adr/0030-stow-the-global-opencode-agents-md.md)).
- **opencode plugins:** opencode auto-loads plugins from
  `~/.config/opencode/plugins/`. The tracked herdr worktree-open plugin
  (`dotfiles/opencode-plugins/`) is stowed there as a file link and opens the Git
  worktrees opencode creates in herdr's sidebar, which otherwise hides a linked
  worktree until it is opened by hand. It is portable, so it is linked like the
  `AGENTS.md` above; herdr's own integration files in that directory stay
  machine-owned ([ADR-0036](adr/0036-stow-the-herdr-worktree-open-plugin.md)).

## Install Flow

1. `install.sh` detects the OS.
2. `brew bundle` installs the toolchain (casks on macOS only), which tracks
   opencode on the 2.x line ([ADR-0032](adr/0032-track-the-opencode-2.x-line.md)).
3. Conflicting files are backed up to `~/.dotfiles-backup/<timestamp>/`. Targets
   that resolve into the repo are skipped.
4. `stow --no-folding` links the dotfiles into `$HOME`.
5. Two files that cannot be linked are reconciled instead: `~/.claude/settings.json`
   is deep-merged from a tracked template
   ([ADR-0019](adr/0019-merge-claude-user-settings.md)), and the opencode client
   config (`tui.jsonc` on 1.x, `cli.json` on 2.x) is copied from the matching
   tracked example when it is missing
   ([ADR-0026](adr/0026-seed-the-client-config-the-installed-version-reads.md)).
   Neither overwrites a file that already exists.
6. Manual steps install iTerm2 and finish the account setup (Tailscale, `op`).

Machines provisioned before [ADR-0031](adr/0031-retire-the-nono-sandbox.md)
still carry nono, its packs, and Supacode's self-installed integration.
`uninstall-nono-supacode.sh` at the repo root removes them once, backing up
real state first. It is not part of `install.sh`: the bootstrap installs, it
does not remove third-party software.

## Relationship to Other Repos

- `automations`: owns the GCP always-on host and its runtime. It can consume
  this repo's dotfiles later so the host and workstation share one config.
- `second-brain`: knowledge store and the source of the research behind these
  decisions.

## Decisions

Every ADR with its current status. Superseded records are kept and name the
record that replaced them.

| ID | Title | Status |
|----|-------|--------|
| [0001](adr/0001-separate-tui-ide-repo.md) | Keep a separate `tui-ide` repo | Accepted |
| [0002](adr/0002-homebrew-bundle-and-gnu-stow.md) | Homebrew Bundle plus GNU Stow for provisioning | Accepted |
| [0003](adr/0003-terminal-clients-iterm2-and-moshi.md) | iTerm2 on macOS and Moshi on iOS | Accepted |
| [0004](adr/0004-herdr-as-multiplexer.md) | herdr as the multiplexer | Accepted |
| [0005](adr/0005-neovim-as-editor.md) | Neovim as the editor | Superseded by [0018](adr/0018-neovim-as-editor-variable.md) |
| [0006](adr/0006-mosh-over-tailscale.md) | mosh over Tailscale, OpenSSH for files | Accepted |
| [0007](adr/0007-agent-surface-in-herdr-pane.md) | Agent surface is the opencode TUI in a herdr pane | Accepted |
| [0008](adr/0008-local-overlay-for-sensitive-values.md) | Overlay files for machine-specific values | Accepted |
| [0009](adr/0009-track-iterm2-preferences.md) | Track iTerm2 preferences from a synced plist | Superseded by [0010](adr/0010-manage-iterm2-plist-in-repo.md) |
| [0010](adr/0010-manage-iterm2-plist-in-repo.md) | Manage the iTerm2 plist in the repo directory | Accepted |
| [0011](adr/0011-lazygit-as-git-client.md) | LazyGit as the git client | Superseded by [0017](adr/0017-lazygit-from-brewfile-or-github-releases.md) |
| [0012](adr/0012-obsidian-compatible-markdown-editing.md) | Obsidian-compatible Markdown editing | Accepted |
| [0013](adr/0013-apply-color-scheme-on-fresh-machine.md) | Apply the tracked color scheme on a fresh machine | Accepted |
| [0014](adr/0014-stow-dotfiles-without-folding.md) | Stow dotfiles without folding | Accepted |
| [0015](adr/0015-run-herdr-server-under-launchd-on-macos.md) | Run the herdr server under launchd on macOS | Accepted |
| [0016](adr/0016-never-back-up-files-that-resolve-into-the-repo.md) | Never back up files that resolve into the repo | Accepted |
| [0017](adr/0017-lazygit-from-brewfile-or-github-releases.md) | LazyGit as the git client, from Brewfile or GitHub releases | Accepted |
| [0018](adr/0018-neovim-as-editor-variable.md) | Neovim as `$EDITOR`, with `vi` aliased to nvim | Accepted |
| [0019](adr/0019-merge-claude-user-settings.md) | Merge Claude Code user settings instead of stowing them | Accepted |
| [0020](adr/0020-sandbox-agent-clis-with-nono.md) | Sandbox the agent CLIs with nono | Superseded by [0031](adr/0031-retire-the-nono-sandbox.md) |
| [0021](adr/0021-derive-nono-profile-from-observed-use.md) | Derive the nono profile from observed session use | Superseded by [0031](adr/0031-retire-the-nono-sandbox.md) |
| [0022](adr/0022-label-sandboxed-agent-for-herdr.md) | Label the sandboxed agent for herdr with `HERDR_AGENT` | Superseded by [0031](adr/0031-retire-the-nono-sandbox.md) |
| [0023](adr/0023-seed-the-opencode-tui-config.md) | Seed the opencode TUI config from a tracked example | Superseded by [0024](adr/0024-seed-the-opencode-client-config.md) |
| [0024](adr/0024-seed-the-opencode-client-config.md) | Seed the opencode client config from a tracked example | Superseded by [0026](adr/0026-seed-the-client-config-the-installed-version-reads.md) |
| [0025](adr/0025-pin-opencode-to-the-1.x-line.md) | Pin opencode to the 1.x line | Superseded by [0032](adr/0032-track-the-opencode-2.x-line.md) |
| [0026](adr/0026-seed-the-client-config-the-installed-version-reads.md) | Seed the client config the installed version reads | Accepted |
| [0027](adr/0027-pin-the-opencode-nono-pack-to-0.2.0.md) | Pin the opencode nono pack to 0.2.0 | Superseded by [0031](adr/0031-retire-the-nono-sandbox.md) |
| [0028](adr/0028-pre-create-opencode-state-dirs-at-bootstrap.md) | Pre-create opencode's state directories at bootstrap | Superseded by [0031](adr/0031-retire-the-nono-sandbox.md) |
| [0029](adr/0029-go-task-as-task-runner.md) | go-task as the task runner | Accepted |
| [0030](adr/0030-stow-the-global-opencode-agents-md.md) | Stow the global opencode AGENTS.md | Accepted |
| [0031](adr/0031-retire-the-nono-sandbox.md) | Retire the nono agent sandbox | Accepted, amended by [0039](adr/0039-caffeinate-the-opencode-tui.md) |
| [0032](adr/0032-track-the-opencode-2.x-line.md) | Track the opencode 2.x line | Accepted |
| [0033](adr/0033-repo-scripts-in-bin-on-path.md) | Repo helper scripts in `bin/` on `$PATH` through a local overlay | Accepted |
| [0034](adr/0034-machine-owned-zshrc-sources-tracked-config.md) | Let the machine own `~/.zshrc` and source a tracked shell config | Accepted |
| [0035](adr/0035-machine-owned-config-includes-tracked-config.md) | Device-local config files are machine-owned and include a tracked config | Accepted |
| [0036](adr/0036-stow-the-herdr-worktree-open-plugin.md) | Stow the herdr worktree-open opencode plugin | Accepted |
| [0037](adr/0037-check-models-tool-and-skill.md) | Model capability testing via `check-models` and an OpenCode skill | Accepted |
| [0038](adr/0038-remove-merged-worktrees-in-git-cleanup.md) | Remove merged Git worktrees and Herdr workspaces in `git-cleanup` | Accepted |
| [0039](adr/0039-caffeinate-the-opencode-tui.md) | Caffeinate the opencode TUI launch on macOS | Accepted |
| [0040](adr/0040-create-and-open-worktrees-in-git-workspace.md) | Create and open Git worktrees with `git-workspace` | Accepted |
| [0041](adr/0041-toggle-laptop-and-vps-modes-with-mac-vps.md) | Toggle laptop and VPS modes with `mac-vps` | Superseded by [0042](adr/0042-check-remote-login-in-mac-vps.md) |
| [0042](adr/0042-check-remote-login-in-mac-vps.md) | Check Remote Login in `mac-vps` instead of toggling it | Accepted |
| [0043](adr/0043-ensure-herdr-integration-and-caffeinate-claude.md) | Ensure Herdr integration and caffeinate Claude Code on macOS | Accepted |
| [0050](adr/0050-review-a-branch-with-git-review.md) | Review a branch against its base with `git-review` | Accepted |
