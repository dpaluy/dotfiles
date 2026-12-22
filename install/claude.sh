#!/usr/bin/env bash
#
# Claude Code configuration
#

header "Claude Code"

if ! command -v claude &> /dev/null; then
    info "Claude Code not installed, skipping configuration"
    return 0 2>/dev/null || exit 0
fi

mkdir -p "$HOME/.claude"

# CLAUDE.md (global instructions)
create_symlink "$DOTFILES_DIR/claude/CLAUDE.md" "$HOME/.claude/CLAUDE.md"

# Custom agents (Explore stays on Haiku rather than inheriting a higher-cost model)
mkdir -p "$HOME/.claude/agents"
for agent in "$DOTFILES_DIR/claude/agents/"*.md; do
    [[ -f "$agent" ]] || continue
    create_symlink "$agent" "$HOME/.claude/agents/$(basename "$agent")"
done

# Output styles
if [[ -d "$DOTFILES_DIR/claude/styles" ]]; then
    mkdir -p "$HOME/.claude/output-styles"
    for style in "$DOTFILES_DIR/claude/styles/"*.md; do
        [[ -f "$style" ]] || continue
        create_symlink "$style" "$HOME/.claude/output-styles/$(basename "$style")"
    done
fi

# Retired hooks: remove stale symlinks and settings.json registrations.
# clarify-long-prompt, optimization-hint, and count-tools pushed current models
# toward confirmation stops and per-turn noise.
retired_hooks=(clarify-long-prompt.sh optimization-hint.sh count-tools.sh)
for name in "${retired_hooks[@]}"; do
    dest="$HOME/.claude/hooks/$name"
    if [[ -L "$dest" ]] && [[ "$(readlink "$dest")" == "$DOTFILES_DIR/claude/hooks/$name" ]]; then
        rm -f "$dest"
        info "Removed retired hook symlink: $name"
    fi
done
settings="$HOME/.claude/settings.json"
if [[ -f "$settings" ]] && command -v jq &>/dev/null \
    && jq -e '[.hooks // {} | .[]? | .[]? | .hooks[]? | .command // ""
        | select(test("clarify-long-prompt\\.sh|optimization-hint\\.sh|count-tools\\.sh"))] | length > 0' "$settings" &>/dev/null; then
    jq '.hooks |= with_entries(
            .value |= (map(.hooks |= map(select((.command // "")
                | test("clarify-long-prompt\\.sh|optimization-hint\\.sh|count-tools\\.sh") | not)))
                | map(select((.hooks | length) > 0)))
        | select((.value | length) > 0))' \
        "$settings" > "$settings.tmp" && mv "$settings.tmp" "$settings"
    info "Unregistered retired hooks from settings.json"
fi

# Hooks (optional)
hooks_installed=true
if [[ -d "$DOTFILES_DIR/claude/hooks" ]]; then
    # Check symlinks
    for hook in "$DOTFILES_DIR/claude/hooks/"*.sh; do
        [[ -f "$hook" ]] || continue
        dest="$HOME/.claude/hooks/$(basename "$hook")"
        if [[ ! -L "$dest" ]] || [[ "$(readlink "$dest")" != "$hook" ]]; then
            hooks_installed=false
            break
        fi
    done
    # Check settings.json registration
    if $hooks_installed && command -v jq &>/dev/null; then
        settings="$HOME/.claude/settings.json"
        if [[ ! -f "$settings" ]] \
            || ! jq -e '.hooks.SessionStart // [] | .[] | .hooks[]? | select(.command | contains("mise-environment.sh"))' "$settings" &>/dev/null; then
            hooks_installed=false
        fi
    fi
fi

if [[ -d "$DOTFILES_DIR/claude/hooks" ]] && $hooks_installed; then
    info "Claude Code hooks already installed"
elif [[ -d "$DOTFILES_DIR/claude/hooks" ]] && ask_yes_no "Install Claude Code hooks?"; then
    mkdir -p "$HOME/.claude/hooks"
    for hook in "$DOTFILES_DIR/claude/hooks/"*.sh; do
        [[ -f "$hook" ]] && create_symlink "$hook" "$HOME/.claude/hooks/$(basename "$hook")"
    done

    # Register hooks in settings.json
    settings="$HOME/.claude/settings.json"
    if command -v jq &> /dev/null; then
        [[ -f "$settings" ]] || echo '{}' > "$settings"

        # SessionStart: persist mise shims for Claude's non-interactive Bash tools
        if ! jq -e '.hooks.SessionStart // [] | .[] | .hooks[]? | select(.command | contains("mise-environment.sh"))' "$settings" &>/dev/null; then
            jq --arg cmd "$HOME/.claude/hooks/mise-environment.sh" \
                '.hooks.SessionStart = (.hooks.SessionStart // []) + [{"matcher":"startup|resume|clear|compact","hooks":[{"type":"command","command":$cmd,"timeout":5}]}]' \
                "$settings" > "$settings.tmp" && mv "$settings.tmp" "$settings"
            info "Registered hook: mise-environment.sh (SessionStart)"
        fi
    else
        warn "jq not found — hooks symlinked but not registered in settings.json"
    fi
fi

# Claude Code settings
# Policy: stay on Claude Code defaults, except compact at 400k.
#   - Auto memory is disabled; persistent instructions are maintained explicitly.
#   - Main model defaults to claude-sonnet-5-6. A Sonnet or Opus 5.6 choice saved
#     with /model, by ID or alias, is kept.
#   - Effort starts at medium for Sonnet 5.6 and Opus 5.6, set per model. A level
#     saved with /effort is kept. Claude Code ignores a top-level effortLevel in
#     user settings for these models, so the one written earlier is removed.
#   - No effort env var: CLAUDE_CODE_EFFORT_LEVEL overrides /effort and per-model
#     modelSettings. Use /effort, which saves a level per model.
#   - Keep the native 1M context. Use autoCompactWindow, not an env override,
#     so /autocompact can still set a different window per model.
# Values an earlier version of this installer wrote are removed below, but only
# when they still hold that exact value, so deliberate local changes survive.
if command -v jq &>/dev/null; then
    settings="$HOME/.claude/settings.json"
    legacy_env='{
        "CLAUDE_CODE_EFFORT_LEVEL": "xhigh",
        "CLAUDE_CODE_DISABLE_ADAPTIVE_THINKING": "1",
        "CLAUDE_CODE_DISABLE_1M_CONTEXT": "1",
        "CLAUDE_CODE_AUTO_COMPACT_WINDOW": "200000",
        "CLAUDE_AUTOCOMPACT_PCT_OVERRIDE": "80",
        "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": "1",
        "CLAUDE_CODE_MAX_TOOL_USE_CONCURRENCY": "6",
        "ENABLE_LSP_TOOL": "1"
    }'
    already_configured=false
    if [[ -f "$settings" ]] && jq -e --argjson legacy "$legacy_env" '
            ([(.env // {}) | to_entries[] | select($legacy[.key] == .value)] | length == 0)
            and .autoCompactWindow == 400000
            and (.model | IN("claude-sonnet-5-6", "claude-opus-5-6", "sonnet", "opus"))
            and .advisorModel != "claude-opus-5-6"
            and .effortLevel != "medium"
            and .modelSettings["claude-sonnet-5-6"].effortLevel != null
            and .modelSettings["claude-opus-5-6"].effortLevel != null
            and .env.CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS == "1"
            and .env.CLAUDE_CODE_DISABLE_AUTO_MEMORY == "1"
            and (.attribution | type == "object" and has("sessionUrl"))' "$settings" &>/dev/null; then
        already_configured=true
    fi

    if $already_configured; then
        info "Claude Code settings already configured"
    elif ask_yes_no "Apply recommended Claude Code settings (Sonnet 5.6 unless Opus 5.6 is already selected, medium effort for both, compact at 400k, remove the deprecated advisor and outdated env overrides, disable auto memory, enable agent teams, no commit attribution)?"; then
        [[ -f "$settings" ]] || echo '{}' > "$settings"
        jq --argjson legacy "$legacy_env" '
            .env = ((.env // {}) | with_entries(select($legacy[.key] != .value)))
            | .env.CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS = "1"
            | .env.CLAUDE_CODE_DISABLE_AUTO_MEMORY = "1"
            | .autoCompactWindow = 400000
            | if (.model | IN("claude-sonnet-5-6", "claude-opus-5-6", "sonnet", "opus")) then . else .model = "claude-sonnet-5-6" end
            | if .advisorModel == "claude-opus-5-6" then del(.advisorModel) else . end
            | if .effortLevel == "medium" then del(.effortLevel) else . end
            | .modelSettings["claude-sonnet-5-6"].effortLevel //= "medium"
            | .modelSettings["claude-opus-5-6"].effortLevel //= "medium"
            | .attribution = ((.attribution // {}) | if type == "object" then . else {} end
                | .commit //= "" | .pr //= ""
                | if has("sessionUrl") then . else .sessionUrl = false end)' \
            "$settings" > "$settings.tmp" && mv "$settings.tmp" "$settings"
        info "Claude Code settings applied"
    fi
else
    warn "jq not found — skipping Claude Code settings"
fi
