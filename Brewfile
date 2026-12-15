# tui-ide: shared toolchain (macOS and Linuxbrew).
# macOS-only casks live in Brewfile.macos; casks that also build on Linuxbrew
# (such as claude-code) live here.
brew "git"
brew "git-lfs"
brew "gh"
brew "ansible"
brew "neovim"
brew "mosh"
brew "herdr"
# opencode comes from the tap, not homebrew-core: the tap ships both lines as
# separate, conflicting formulae (anomalyco/tap/opencode = 1.x,
# anomalyco/tap/opencode-v2 = 2.x) while core moved onto 2.x. We track the 2.x
# line (ADR-0032); the tap formula is the fresher 2.x channel. A custom provider
# must name its runtime package on 2.x, or it fails with `Unsupported package`
# (see README).
brew "anomalyco/tap/opencode-v2"
# devcontainer is the Dev Containers CLI. Homebrew installs it as the npm
# package @devcontainers/cli, so it brings node in as a dependency.
brew "devcontainer"
cask "claude-code"
brew "ripgrep"
brew "fd"
# tree-sitter-cli compiles parsers for nvim treesitter plugins (:checkhealth).
brew "tree-sitter-cli"
brew "stow"
brew "jq"
brew "lazygit"
tap "cavanaug/tap-extras"
tap "anomalyco/tap"
brew "cavanaug/tap-extras/mermaid-ascii"
brew "hashicorp/tap/terraform"
# go-task is Task (taskfile.dev), the build/task runner (ADR-0029).
brew "go-task"
brew "k9s"
brew "helm"
brew "awscli"
