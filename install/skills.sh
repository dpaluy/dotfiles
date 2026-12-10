#!/usr/bin/env bash
#
# Agent Skills Setup (shared across AI tools)
# Symlinks dotfiles skills + external skill repos into standard locations
#

SKILLS_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$SKILLS_SCRIPT_DIR/.." && pwd)}"
source "$SKILLS_SCRIPT_DIR/lib.sh"

install_claude="${install_claude:-false}"

if [[ "${1:-}" == "help" || "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
    cat <<'USAGE'
Usage: ./install/skills.sh

Install or update the shared Agent Skills and optional Claude shaping skills.
USAGE
    exit 0
fi

# Keep qmd's packaged Agent Skill aligned with the installed qmd version.
if command -v qmd &>/dev/null; then
    qmd skill install --global --force
    info "Installed qmd skill into ~/.agents/skills/qmd"
fi

# ─────────────────────────────────────────────────────────────────────────────
# Dotfiles skills (agents/skills/)
# ─────────────────────────────────────────────────────────────────────────────
# The Agent Skills standard (agentskills.io) uses ~/.agents/
# Always set up skills if the directory exists — tools may already be installed

# agents/skills-macos/ holds skills for macOS-only tools such as Rex.
skill_sources=()
[[ -d "$DOTFILES_DIR/agents/skills" ]] && skill_sources+=("$DOTFILES_DIR/agents/skills")
[[ "$(detect_os)" == "macos" && -d "$DOTFILES_DIR/agents/skills-macos" ]] && skill_sources+=("$DOTFILES_DIR/agents/skills-macos")

link_dotfiles_skills() {
    local dest="$1" source skill_dir
    mkdir -p "$dest"
    for source in "${skill_sources[@]}"; do
        for skill_dir in "$source"/*/; do
            [[ -d "$skill_dir" ]] || continue
            create_symlink "$skill_dir" "$dest/$(basename "$skill_dir")"
        done
    done
}

if (( ${#skill_sources[@]} )); then
    # ~/.agents/skills: shared Agent Skills standard (agentskills.io)
    if ask_yes_no "Symlink dotfiles skills into ~/.agents/skills?"; then
        link_dotfiles_skills "$HOME/.agents/skills"
    fi

    # ~/.claude/skills: Claude Code skills
    if ($install_claude || command -v claude &> /dev/null) && ask_yes_no "Symlink dotfiles skills into ~/.claude/skills?"; then
        link_dotfiles_skills "$HOME/.claude/skills"
    fi
fi

# ─────────────────────────────────────────────────────────────────────────────
# Shaping Skills (Shape Up methodology for Claude Code)
# https://github.com/rjs/shaping-skills
# ─────────────────────────────────────────────────────────────────────────────
if ($install_claude || command -v claude &> /dev/null) && ask_yes_no "Install shaping skills (Shape Up methodology for Claude Code)?"; then
    SHAPING_SKILLS_DIR="$HOME/.claude/shaping-skills"
    if [[ -d "$SHAPING_SKILLS_DIR/.git" ]]; then
        info "Updating shaping-skills..."
        git -C "$SHAPING_SKILLS_DIR" pull --ff-only 2>/dev/null || warn "Could not update shaping-skills (pull failed)"
    else
        info "Cloning shaping-skills..."
        mkdir -p "$(dirname "$SHAPING_SKILLS_DIR")"
        git clone https://github.com/rjs/shaping-skills.git "$SHAPING_SKILLS_DIR"
    fi

    if [[ -d "$SHAPING_SKILLS_DIR" ]]; then
        mkdir -p "$HOME/.claude/skills"
        for skill_dir in "$SHAPING_SKILLS_DIR"/*/; do
            [[ -d "$skill_dir" ]] || continue
            skill_name="$(basename "$skill_dir")"
            # Skip non-skill directories (e.g., hooks)
            ls "$skill_dir"[Ss][Kk][Ii][Ll][Ll].[Mm][Dd] &>/dev/null || continue
            create_symlink "$skill_dir" "$HOME/.claude/skills/$skill_name"
        done
        info "Shaping skills linked into ~/.claude/skills/"
    fi
fi
