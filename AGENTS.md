# Dotfiles for Mac and Linux

Shared configuration for macOS and Linux. Private values belong in `~/.local/dotfiles/` and must not be committed.

## Scope

"Add X" means update the declarative configuration or install list so `install.sh` can reproduce it. Run installation only when requested.

## Configuration contracts

- Preserve machine-owned wrappers in `~/.zshrc`, `~/.zshenv`, `~/.zprofile`, and `~/.config/git/config`. They source or include shared files.
- Preserve local SSH hosts through an `Include`, and merge OpenCode defaults into its local JSON file.
- Codex TOML profiles are copied. Do not replace them with symlinks or overwrite runtime state as part of a repository edit.
- Pi `settings.json` is symlinked to dotfiles by user choice. Pi settings changes can update the tracked file. Pi also writes runtime keys that a git clean filter strips, so `git status` can show it modified with an empty diff; leave it alone unless the diff is non-empty.
- Agent instruction files and individual skill directories are symlinked by their installers. Editing these sources can affect linked installations.
- Use mise for runtime versions and the helpers in `zsh/path` for PATH changes. Do not hardcode version-specific paths.
- Keep OS-specific behavior in the matching macOS or Linux module.

## Task-specific references

- For installer changes, use [install/AGENTS.md](install/AGENTS.md).
- For configuration destinations, wrapper behavior, or shell loading order, use [docs/configuration-map.md](docs/configuration-map.md).
- Agent defaults live in `codex/AGENTS.md`, `pi/AGENTS.md`, `opencode/AGENTS.md`, and `claude/CLAUDE.md`. Each file is tuned for its own tool and model; do not sync rules between them.
- Repository-owned skills live in `codex/skills/`, linked into `~/.agents/skills`; `install/skills.sh` also links any skill placed in `agents/skills/`. Keep skill descriptions narrow and read supporting references only when relevant.

## Validation

Run `bash bin/check` for shell or installer changes. Documentation-only changes need link and structure checks; do not run `install.sh` or `brew bundle` as validation.
