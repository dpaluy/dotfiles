# Dotfiles for Mac and Linux

## What This Is

Cross-platform dotfiles repository (macOS + Linux) using a public/private configuration split pattern. Public configs are version-controlled here; private configs (API keys, machine-specific settings) go in `~/.local/dotfiles/` and are never committed.

## Commands

```bash
# Install/update dotfiles (creates symlinks, installs packages)
./install.sh

# Test zsh config changes without restarting terminal
source ~/.zshrc

# Update Homebrew packages (macOS)
brew bundle --file=~/dotfiles/Brewfile
```

## Architecture

**Install Script Structure**: Modular design in `install/` directory:
```
install.sh              ← Orchestrator
install/
├── lib.sh              ← Utilities (colors, helpers, prompts)
├── macos.sh            ← Homebrew, fonts, Raycast, LazyVim
├── linux.sh            ← System packages, fonts
├── common.sh           ← Oh My Zsh, Atuin, shell setup
├── cli-tools.sh        ← Optional CLI tools (Google CLI, etc.)
├── multiplexer.sh      ← Optional Herdr multiplexer + herdr-ohmyzsh plugin
├── rex.sh             ← Optional Rex configuration symlink
├── ai-tools.sh         ← AI tool selection + installation orchestrator
├── antigravity.sh      ← Antigravity CLI installation + tool permission default
├── omp.sh             ← OMP plugins
├── pi.sh              ← pi extensions (packages from pi/settings.json) + durable-subagents config
├── mcp.sh              ← MCP server registration (fsearch, qmd, Perplexity for OpenCode)
├── skills.sh           ← Agent skills setup (dotfiles + external repos)
├── claude.sh           ← Claude Code config (CLAUDE.md, hooks, settings.json)
├── codex.sh            ← Codex config (AGENTS.md, config.toml)
├── codex-config-sync.py ← Managed-key drift report/sync for the copied Codex config (used by codex.sh)
├── opencode.sh         ← OpenCode config (AGENTS.md, opencode.json)
├── symlinks.sh         ← Config symlinks
└── local-config.sh     ← Template creation
```
See [install/AGENTS.md](../install/AGENTS.md) for module details.

**Cross-Platform Strategy**: OS-specific code uses `$OSTYPE` conditionals:
```bash
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS specific
elif [[ "$OSTYPE" == "linux"* ]]; then
    # Linux specific
fi
```

**Symlink Strategy**: `install/symlinks.sh` creates symlinks to expected locations, except where a local wrapper is needed:
- `git/config` → included from `~/.config/git/config` (local wrapper, not symlinked)
- `git/ignore` → `~/.config/git/ignore`
- `ghostty/config` → `~/.config/ghostty/config`
- `rex/init.lua` → `${XDG_CONFIG_HOME:-~/.config}/rex/init.lua` (opt-in via `install/rex.sh`; app installation is separate)
- `starship/starship.toml` → `~/.config/starship.toml`
- `ssh/config` → included in `~/.ssh/config` via `Include` (preserves local hosts)
- `claude/CLAUDE.md` → `~/.claude/CLAUDE.md` (via `install/claude.sh`)
- `claude/agents/*.md` → `~/.claude/agents/*.md` (individual agent symlinks via `install/claude.sh`; `Explore` uses Haiku)
- `claude/hooks/*.sh` → `~/.claude/hooks/*.sh` (optional, registers in settings.json)
- `codex/config.toml` → `~/.codex/config.toml` (copied, not symlinked)
- `codex/*.config.toml` → `~/.codex/*.config.toml` (named profiles copied, not symlinked)
- `codex/agents/*.toml` → `~/.codex/agents/*.toml` (individual agent symlinks via `install/codex.sh`)
- `codex/skills/*` → `~/.agents/skills/*` (Codex-specific skill symlinks via `install/codex.sh`)
- `codex/AGENTS.md` → `~/.codex/AGENTS.md` (if codex installed)
- `opencode/AGENTS.md` → `~/.config/opencode/AGENTS.md` (if opencode installed)
- `install/antigravity.sh` → sets `toolPermission` to `always-proceed` in `~/.gemini/antigravity-cli/settings.json` for installed `agy`, preserving other settings. This skips tool approval prompts.
- `opencode/opencode.json` → merged into `~/.config/opencode/opencode.json` (local values win, except the qmd MCP entry and the plugin list, which dotfiles owns; backup kept on change)
- `gh-dash/config.yml` → `~/.config/gh-dash/config.yml`
- `worktrunk/config.toml` → `~/.config/worktrunk/config.toml` (if wt installed)
- `hunk/config.toml` → `~/.config/hunk/config.toml` (if hunk installed)
- `ruby/gemrc` → `~/.gemrc`
- `npm/npmrc` → `~/.npmrc`
- `uv/uv.toml` → `~/.config/uv/uv.toml`
- `atuin/config.toml` → `~/.config/atuin/config.toml` (if atuin installed)
- `pi/models.json` → `~/.pi/agent/models.json`
- `pi/settings.json` → `~/.pi/agent/settings.json` (symlinked; Pi settings changes update the tracked file)
- `pi/agents/*.md` → `~/.pi/agent/agents/*.md` (symlinked by `install/pi.sh`; existing definitions are preserved)
- `pi/durable-subagents/config.json` → `${DSA_HOME:-~/.pi/durable-subagents}/config.json` (copied only when absent; runtime state and local configuration are preserved)
- `npm:pi-durable-subagents` → the sole subagent provider installed via `install/pi.sh`; exposes `subagents` and `/subagents`. Legacy subagent-manager files are left on disk but no longer loaded by shared settings.
- `npm:pi-claude-bridge` → installed as a Pi package via `install/pi.sh`
- `praneybehl/omp-reflect` → installed at a pinned revision via `install/omp.sh` only when OMP is explicitly selected during AI tool installation (`install_omp=true`; default false)
- `robbyrussell/herdr-ohmyzsh` → installed via `install/multiplexer.sh` (`herdr plugin install`) when herdr is present
- `pi/AGENTS.md` → `~/.pi/agent/AGENTS.md` (if pi installed)
- `agents/skills/*` → `~/.agents/skills/*` (individual skill symlinks via `install/skills.sh`)
- `~/.claude/shaping-skills/*` → `~/.claude/skills/*` (cloned from github.com/rjs/shaping-skills via `install/skills.sh`)

**Special Case - ~/.zshrc**: Uses wrapper pattern instead of symlink.
- `~/.zshrc` (local file) sources `~/dotfiles/zsh/zshrc`
- External tools can safely append their initialization lines
- This prevents tool-added lines from polluting version-controlled files

**Special Case - ~/.zshenv**: Uses the same wrapper pattern for non-interactive shells.
- `~/.zshenv` (local file) sources `~/dotfiles/zsh/zshenv`
- The shared file prepends mise shims so Codex and other non-interactive zsh processes resolve project runtimes
- Machine-specific environment additions remain in the local wrapper

**Special Case - ~/.zprofile**: Preserves existing login-shell additions.
- `install/symlinks.sh` appends a source line for `~/dotfiles/zsh/zprofile`
- The shared file reapplies `zsh/zshenv` after macOS `/etc/zprofile` runs `path_helper`
- Existing additions such as OrbStack remain untouched

**Special Case - Git Config**: Uses a local wrapper instead of a symlink.
- `~/.config/git/config` is the live machine-owned file
- It includes `~/dotfiles/git/config` for shared settings
- Tool-managed auth and machine-local settings live directly in `~/.config/git/config`
- This prevents `gh auth setup-git` and similar commands from dirtying the repo

**Zsh Loading Order** (`zsh/zshrc`):
1. `zsh/zshenv` prepends mise shims for every zsh process
2. Login shells reapply it through `zsh/zprofile` after system PATH setup
3. Oh My Zsh initialization (plugins: gitfast, z, fzf, zsh-autosuggestions, etc.)
4. Public modules: `zsh/{path,exports,aliases,functions,ai,rails}`
5. OS-specific: `zsh/macos` (darwin) or `zsh/linux` (linux)
6. Local overrides: `~/.local/dotfiles/*.local`
7. Tool initializations: mise, starship, atuin, fzf

**Public/Private Split**:
- Public (this repo): Shareable configurations
- Private (`~/.local/dotfiles/`): `exports.local`, `ai.local`, etc.

**PATH Management** (`zsh/path`): Uses `path_prepend()` and `path_append()` helpers to avoid duplicates. Never hardcode version-specific paths—mise handles language versions. Linux hunk installs live in `~/.hunk/bin`; Homebrew hunk is already on PATH.

## Intent Interpretation

This is a declarative repo. "Add X" (a tool, extension, package) means editing the relevant config or install list — not running the install command. Changes should be reproducible across machines via `install.sh`.

## Key Design Decisions

- **Single repo** for both macOS and Linux (OS conditionals, not separate repos)
- **mise** over asdf for version management (faster, simpler)
- **Oh My Zsh** with z plugin for directory jumping
- **LazyVim** for neovim configuration (installed separately to ~/.config/nvim)
- **XDG-style paths** for git config (`~/.config/git/`)

## OS-Specific Files

- `zsh/macos` - macOS-only shell settings (Finder aliases, etc.)
- `zsh/linux` - Linux-only shell settings (xclip aliases, xdg-open, etc.)
- `install/macos.sh` - macOS installation (Homebrew, fonts, LazyVim)
- `install/linux.sh` - Linux installation (packages, fonts)
- `Brewfile` - macOS Homebrew packages
