# Dotfiles for Mac and Linux

Shared configuration for macOS and Linux. Private values belong in `~/.local/dotfiles/` and must not be committed.

## Scope

- "Add X" means update the declarative configuration or install list so `install.sh` can reproduce it. Run installation only when requested.
- When editing agent instructions, preserve model defaults, profiles, and worker assignments unless the user requests changes to them.

## Actionable Responses

- When a response contains multiple actions, present them as a numbered list in execution order.
- Put one concrete action per step. Start each step with a verb.
- List prerequisites before dependent actions.
- If an action is blocked, state what is missing instead of guessing.
- When asked for a plan or instructions only, do not execute the actions.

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
- Keep dotfiles rules here. [Codex](codex/AGENTS.md), [Pi](pi/AGENTS.md), [OpenCode](opencode/AGENTS.md), and [Claude](claude/CLAUDE.md) each have their own instruction file. Edit each file directly; do not replace them with one shared file linked to every agent.
- Repository-owned skills live in `agents/skills/`, `agents/skills-macos/` (linked only on macOS), and `codex/skills/`. Keep skill descriptions narrow and read supporting references only when relevant.

## Validation

- Run `bash bin/check` for shell or installer changes.
- Check links and document structure for documentation changes.
- Never run `install.sh` or `brew bundle` as validation.
