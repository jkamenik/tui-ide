# Architecture Decision Records

One decision per file, `NNNN-slug.md`. Accepted records are immutable; replace
one by adding a new ADR that supersedes it. Correcting typos, grammar, or a
broken cross-reference link in an accepted record is not a change of decision
and may be fixed in place.

See [Architecture](../architecture.md) for the compiled current state.

| ID | Title | Status | Date |
|----|-------|--------|------|
| [0001](0001-separate-tui-ide-repo.md) | Keep a separate `tui-ide` repo | Accepted | 2026-09-16 |
| [0002](0002-homebrew-bundle-and-gnu-stow.md) | Homebrew Bundle plus GNU Stow for provisioning | Accepted | 2026-09-16 |
| [0003](0003-terminal-clients-iterm2-and-moshi.md) | iTerm2 on macOS and Moshi on iOS | Accepted | 2026-09-16 |
| [0004](0004-herdr-as-multiplexer.md) | herdr as the multiplexer | Accepted | 2026-09-16 |
| [0005](0005-neovim-as-editor.md) | Neovim as the editor | Superseded by [0018](0018-neovim-as-editor-variable.md) | 2026-09-16 |
| [0006](0006-mosh-over-tailscale.md) | mosh over Tailscale, OpenSSH for files | Accepted | 2026-09-16 |
| [0007](0007-agent-surface-in-herdr-pane.md) | Agent surface is the opencode TUI in a herdr pane | Accepted | 2026-09-16 |
| [0008](0008-local-overlay-for-sensitive-values.md) | Overlay files for machine-specific values | Accepted | 2026-09-16 |
| [0009](0009-track-iterm2-preferences.md) | Track iTerm2 preferences from a synced plist | Superseded by [0010](0010-manage-iterm2-plist-in-repo.md) | 2026-09-16 |
| [0010](0010-manage-iterm2-plist-in-repo.md) | Manage the iTerm2 plist in the repo directory | Accepted | 2026-09-16 |
| [0011](0011-lazygit-as-git-client.md) | LazyGit as the git client | Superseded by [0017](0017-lazygit-from-brewfile-or-github-releases.md) | 2026-09-16 |
| [0012](0012-obsidian-compatible-markdown-editing.md) | Obsidian-compatible Markdown editing | Accepted | 2026-09-17 |
| [0013](0013-apply-color-scheme-on-fresh-machine.md) | Apply the tracked color scheme on a fresh machine | Accepted; opencode clause superseded by [0023](0023-seed-the-opencode-tui-config.md) | 2026-09-22 |
| [0014](0014-stow-dotfiles-without-folding.md) | Stow dotfiles without folding | Accepted | 2026-09-22 |
| [0015](0015-run-herdr-server-under-launchd-on-macos.md) | Run the herdr server under launchd on macOS | Accepted | 2026-09-22 |
| [0016](0016-never-back-up-files-that-resolve-into-the-repo.md) | Never back up files that resolve into the repo | Accepted | 2026-09-27 |
| [0017](0017-lazygit-from-brewfile-or-github-releases.md) | LazyGit as the git client, from Brewfile or GitHub releases | Accepted | 2026-09-27 |
| [0018](0018-neovim-as-editor-variable.md) | Neovim as `$EDITOR`, with `vi` aliased to nvim | Accepted | 2026-09-28 |
| [0019](0019-merge-claude-user-settings.md) | Merge Claude Code user settings instead of stowing them | Accepted | 2026-09-28 |
| [0020](0020-sandbox-agent-clis-with-nono.md) | Sandbox the agent CLIs with nono | Superseded by [0031](0031-retire-the-nono-sandbox.md) | 2026-09-28 |
| [0021](0021-derive-nono-profile-from-observed-use.md) | Derive the nono profile from observed session use | Superseded by [0031](0031-retire-the-nono-sandbox.md) | 2026-09-28 |
| [0022](0022-label-sandboxed-agent-for-herdr.md) | Label the sandboxed agent for herdr with `HERDR_AGENT` | Superseded by [0031](0031-retire-the-nono-sandbox.md) | 2026-09-28 |
| [0023](0023-seed-the-opencode-tui-config.md) | Seed the opencode TUI config from a tracked example | Superseded by [0024](0024-seed-the-opencode-client-config.md) | 2026-09-28 |
| [0024](0024-seed-the-opencode-client-config.md) | Seed the opencode client config from a tracked example | Superseded by [0026](0026-seed-the-client-config-the-installed-version-reads.md) | 2026-10-02 |
| [0025](0025-pin-opencode-to-the-1.x-line.md) | Pin opencode to the 1.x line | Superseded by [0032](0032-track-the-opencode-2.x-line.md) | 2026-10-02 |
| [0026](0026-seed-the-client-config-the-installed-version-reads.md) | Seed the client config the installed version reads | Accepted | 2026-10-02 |
| [0027](0027-pin-the-opencode-nono-pack-to-0.2.0.md) | Pin the opencode nono pack to 0.2.0 | Superseded by [0031](0031-retire-the-nono-sandbox.md) | 2026-10-07 |
| [0028](0028-pre-create-opencode-state-dirs-at-bootstrap.md) | Pre-create opencode's state directories at bootstrap | Superseded by [0031](0031-retire-the-nono-sandbox.md) | 2026-10-06 |
| [0029](0029-go-task-as-task-runner.md) | go-task as the task runner | Accepted | 2026-10-07 |
| [0030](0030-stow-the-global-opencode-agents-md.md) | Stow the global opencode AGENTS.md | Accepted | 2026-10-08 |
| [0031](0031-retire-the-nono-sandbox.md) | Retire the nono agent sandbox | Accepted, amended by [0039](0039-caffeinate-the-opencode-tui.md) | 2026-10-13 |
| [0032](0032-track-the-opencode-2.x-line.md) | Track the opencode 2.x line | Accepted | 2026-10-13 |
| [0033](0033-repo-scripts-in-bin-on-path.md) | Repo helper scripts live in `bin/` and reach `$PATH` through a local overlay | Accepted | 2026-10-14 |
| [0034](0034-machine-owned-zshrc-sources-tracked-config.md) | Let the machine own `~/.zshrc` and source a tracked shell config | Accepted | 2026-10-15 |
| [0035](0035-machine-owned-config-includes-tracked-config.md) | Device-local config files are machine-owned and include a tracked config | Accepted | 2026-10-15 |
| [0036](0036-stow-the-herdr-worktree-open-plugin.md) | Stow the herdr worktree-open opencode plugin | Accepted | 2026-10-15 |
| [0037](0037-check-models-tool-and-skill.md) | Model capability testing via `check-models` and an OpenCode skill | Accepted | 2026-10-20 |
| [0038](0038-remove-merged-worktrees-in-git-cleanup.md) | Remove merged Git worktrees and Herdr workspaces in `git-cleanup` | Accepted | 2026-10-20 |
| [0039](0039-caffeinate-the-opencode-tui.md) | Caffeinate the opencode TUI launch on macOS | Accepted | 2026-10-21 |
| [0040](0040-create-and-open-worktrees-in-git-workspace.md) | Create and open Git worktrees with `git-workspace` | Accepted | 2026-10-23 |
| [0041](0041-toggle-laptop-and-vps-modes-with-mac-vps.md) | Toggle laptop and VPS modes with `mac-vps` | Superseded by [0042](0042-check-remote-login-in-mac-vps.md) | 2026-10-25 |
| [0042](0042-check-remote-login-in-mac-vps.md) | Check Remote Login in `mac-vps` instead of toggling it | Accepted | 2026-10-25 |
| [0043](0043-ensure-herdr-integration-and-caffeinate-claude.md) | Ensure Herdr integration and caffeinate Claude Code on macOS | Accepted | 2026-11-13 |
| [0044](0044-seed-a-warm-burnout-claude-code-theme.md) | Seed a Warm Burnout custom theme for Claude Code | Accepted | 2026-11-13 |
| [0045](0045-stow-a-claude-code-status-line.md) | Stow a Claude Code status line for model, context, and usage limits | Accepted | 2026-11-13 |
| [0046](0046-add-claudecode-nvim.md) | Add claudecode.nvim as the Claude Code IDE bridge | Accepted | 2026-11-19 |
| [0047](0047-install-toolsmith-and-sync-its-tools-repo.md) | Install toolsmith and sync its tools repo between machines | Accepted | 2026-11-24 |
| [0048](0048-add-kubectl-nvim.md) | Add kubectl.nvim as the in-editor Kubernetes browser | Accepted | 2026-11-24 |
| [0049](0049-stow-global-claude-md-and-a-toolsmith-nudge-hook.md) | Stow the global Claude Code CLAUDE.md and a toolsmith nudge hook | Accepted | 2026-11-25 |
| [0050](0050-review-a-branch-with-git-review.md) | Review a branch against its base with `git-review` | Accepted | 2026-12-17 |


## Format

Each ADR uses: Status, Context, Decision, Consequences (Positive, Negative,
Neutral), and See Also. Keep them short and in active voice.
