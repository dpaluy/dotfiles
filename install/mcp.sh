#!/usr/bin/env bash
#
# MCP Server Registration (fsearch, qmd, Perplexity for OpenCode)
# Registers MCP servers with installed AI coding assistants
#

# fsearch has a separate module so installation can be checked without restarting qmd.
source "$DOTFILES_DIR/install/fsearch.sh"

# ─────────────────────────────────────────────────────────────────────────────
# qmd MCP daemon — register with all installed AI tools
# ─────────────────────────────────────────────────────────────────────────────
if command -v qmd &> /dev/null; then
    QMD_MCP_URL="http://localhost:8181/mcp"

    # Install and start qmd MCP daemon service.
    # Use the discovered qmd executable directly; service managers can execute
    # symlinks, and this avoids introducing a python3 dependency just to
    # canonicalize the path.
    QMD_BIN="$(command -v qmd)"
    BUN_DIR="$(dirname "$(command -v bun)")"
    NODE_DIR="$(dirname "$(command -v node 2>/dev/null || echo /usr/bin/node)")"
    if [[ "$OSTYPE" == "darwin"* ]]; then
        plist="$HOME/Library/LaunchAgents/com.tobilu.qmd.plist"
        mkdir -p "$HOME/Library/LaunchAgents"
        sed -e "s|__QMD_BIN__|$QMD_BIN|g" -e "s|__BUN_DIR__|$BUN_DIR|g" -e "s|__NODE_DIR__|$NODE_DIR|g" \
            "$DOTFILES_DIR/qmd/com.tobilu.qmd.plist" > "$plist"
        # bootout + bootstrap to reload; if not loaded yet, just bootstrap
        if launchctl bootout "gui/$(id -u)/com.tobilu.qmd" 2>/dev/null; then
            while launchctl print "gui/$(id -u)/com.tobilu.qmd" &>/dev/null; do sleep 0.1; done
        fi
        launchctl bootstrap "gui/$(id -u)" "$plist" || warn "launchctl bootstrap failed for qmd MCP service"
        info "Installed qmd MCP launchd service ($QMD_BIN)"
    elif [[ "$OSTYPE" == "linux"* ]]; then
        unit_dir="$HOME/.config/systemd/user"
        mkdir -p "$unit_dir"
        sed -e "s|__QMD_BIN__|$QMD_BIN|g" -e "s|__BUN_DIR__|$BUN_DIR|g" -e "s|__NODE_DIR__|$NODE_DIR|g" \
            "$DOTFILES_DIR/qmd/qmd-mcp.service" > "$unit_dir/qmd-mcp.service"
        systemctl --user daemon-reload || warn "systemctl daemon-reload failed"
        systemctl --user enable --now qmd-mcp.service || warn "Could not enable qmd-mcp.service"
        info "Installed qmd MCP systemd user service ($QMD_BIN)"
    fi

    # Claude Code — skip if qmd plugin is installed (plugin manages its own MCP);
    # otherwise ensure HTTP transport registration (replace stale stdio if present)
    if command -v claude &> /dev/null; then
        if [[ -d "$HOME/.claude/plugins/marketplaces/qmd" ]]; then
            # Plugin manages its own MCP; remove manual registration if it exists
            claude mcp remove qmd 2>/dev/null && info "Removed manual qmd MCP (plugin manages its own)"
        else
            # Re-register unconditionally to fix stale stdio registrations
            claude mcp remove qmd 2>/dev/null || true
            claude mcp add --transport http --scope user qmd "$QMD_MCP_URL"
            info "Registered qmd MCP with Claude Code (http)"
        fi
    fi

    # Codex — config.toml is copied, not symlinked; ensure correct URL
    if command -v codex &> /dev/null && [[ -f "$HOME/.codex/config.toml" ]]; then
        if grep -q '\[mcp_servers\.qmd\]' "$HOME/.codex/config.toml"; then
            # Update existing entry to correct URL
            sed -i.bak '/\[mcp_servers\.qmd\]/,/^$\|^\[/{s|url = .*|url = "'"$QMD_MCP_URL"'"|;}' \
                "$HOME/.codex/config.toml" && rm -f "$HOME/.codex/config.toml.bak"
            info "Updated qmd MCP URL in Codex config"
        else
            cat >> "$HOME/.codex/config.toml" <<TOML

[mcp_servers.qmd]
url = "$QMD_MCP_URL"
TOML
            info "Registered qmd MCP with Codex"
        fi
    fi

    # OpenCode — installer merges shared config into the live local config
    if command -v opencode &> /dev/null; then
        info "qmd MCP already configured in opencode.json via shared OpenCode config"
    fi
fi

# Perplexity MCP is optional and only registered with OpenCode.
if command -v opencode &>/dev/null && ask_yes_no "Install Perplexity MCP for OpenCode (AI-powered web search)?"; then
    if ! ensure_node; then
        warn "npm not found — cannot install Perplexity MCP"
    else
        # Source only the private AI environment, not the interactive zsh config.
        perplexity_mcp_shell='source ~/.local/dotfiles/ai.local >/dev/null 2>&1; exec npx -yq @perplexity-ai/mcp-server'

        if [[ -z "${PERPLEXITY_API_KEY:-}" ]]; then
            warn "PERPLEXITY_API_KEY not set — add it to ~/.local/dotfiles/ai.local"
        fi

        oc_config="$HOME/.config/opencode/opencode.json"
        if [[ -f "$oc_config" ]] && command -v jq &>/dev/null; then
            jq --arg shell "$perplexity_mcp_shell" \
                '.mcp.perplexity = {"type":"local","command":["zsh","-lc",$shell],"enabled":true}' \
                "$oc_config" > "$oc_config.tmp" && mv "$oc_config.tmp" "$oc_config"
            info "Configured Perplexity MCP for OpenCode"
        else
            warn "OpenCode config not found or jq unavailable"
        fi
    fi
fi
