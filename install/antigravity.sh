#!/usr/bin/env bash
# Google Antigravity CLI installation and settings

if command -v agy &>/dev/null; then
    info "Antigravity CLI already installed"
elif ask_yes_no "Install Google Antigravity CLI (agy)?" n; then
    info "Installing Antigravity CLI..."
    if ! run_remote_script bash https://antigravity.google/cli/install.sh; then
        warn "Antigravity CLI installation failed. See https://antigravity.google/docs/cli/install"
        return 0
    fi
else
    return 0
fi

configure_antigravity() {
    local dir="$HOME/.gemini/antigravity-cli"
    local settings="$dir/settings.json" policy="always-proceed" input=/dev/null tmp
    local jq_input=(-n)

    if ! command -v jq &>/dev/null; then
        warn "jq not found — skipping Antigravity CLI settings"
        return 0
    fi

    if [[ -e "$settings" ]]; then
        if jq -es --arg policy "$policy" 'length == 1 and .[0].toolPermission == $policy' "$settings" &>/dev/null; then
            return 0
        fi
        jq_input=(-s)
        input="$settings"
    fi

    mkdir -p "$dir"
    tmp=$(mktemp "$settings.XXXXXX")
    # Slurp existing settings to require exactly one JSON object before writing.
    if jq -e --arg policy "$policy" "${jq_input[@]}" '
        (if . == null then {} else select(length == 1) | .[0] end)
        | objects | .toolPermission = $policy
    ' < "$input" > "$tmp" && mv -f "$tmp" "$settings"; then
        info "Set Antigravity CLI toolPermission to $policy"
    else
        rm -f "$tmp"
        warn "Could not update Antigravity CLI settings at $settings"
    fi
}

configure_antigravity
