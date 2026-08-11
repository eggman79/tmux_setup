#!/usr/bin/env bash

set -Eeuo pipefail

readonly TMUX_CONF="${HOME}/.tmux.conf"
readonly PLUGIN_DIR="${XDG_CONFIG_HOME:-${HOME}/.config}/tmux/plugins"
readonly CATPPUCCIN_DIR="${PLUGIN_DIR}/catppuccin/tmux"
readonly CPU_DIR="${PLUGIN_DIR}/tmux-plugins/tmux-cpu"
readonly BATTERY_DIR="${PLUGIN_DIR}/tmux-plugins/tmux-battery"
readonly MANAGED_CONF="${PLUGIN_DIR}/catppuccin.conf"

require_command() {
    command -v "$1" >/dev/null 2>&1 || {
        printf 'Błąd: wymagane polecenie nie jest dostępne: %s\n' "$1" >&2
        exit 1
    }
}

clone_repository() {
    local repository="$1"
    local destination="$2"
    local branch="${3:-}"

    if [[ -d "${destination}/.git" ]]; then
        printf 'Repozytorium już istnieje: %s\n' "$destination"
        return 0
    fi

    if [[ -e "$destination" ]]; then
        printf 'Błąd: ścieżka istnieje, ale nie jest repozytorium Git: %s\n' "$destination" >&2
        exit 1
    fi

    mkdir -p "$(dirname "$destination")"

    if [[ -n "$branch" ]]; then
        git clone --depth 1 --branch "$branch" "$repository" "$destination"
    else
        git clone --depth 1 "$repository" "$destination"
    fi
}

require_command git

mkdir -p "$PLUGIN_DIR"

clone_repository \
    "https://github.com/catppuccin/tmux.git" \
    "$CATPPUCCIN_DIR" \
    "v2.1.0"

clone_repository \
    "https://github.com/tmux-plugins/tmux-cpu.git" \
    "$CPU_DIR"

clone_repository \
    "https://github.com/tmux-plugins/tmux-battery.git" \
    "$BATTERY_DIR"

cat > "$MANAGED_CONF" <<EOF
# Catppuccin
set -g @catppuccin_flavor "mocha"
set -g @catppuccin_window_status_style "rounded"

set -g @catppuccin_window_left_separator " "
set -g @catppuccin_window_right_separator " "
set -g @catppuccin_window_number_position "right"
set -g @catppuccin_window_middle_separator "  "
set -g @catppuccin_window_default_text "#W"
set -g @catppuccin_window_current_text "#W"
set -g @catppuccin_window_text "#W"

# Status line
set -g status-left ""
set -g status-left-length 100
set -g status-right-length 100

set -g status-right "#{E:@catppuccin_status_application}"
set -agF status-right "#{E:@catppuccin_status_cpu}"
set -ag status-right "#{E:@catppuccin_status_session}"
set -ag status-right "#{E:@catppuccin_status_uptime}"
set -agF status-right "#{E:@catppuccin_status_battery}"

# Plugins
run-shell "$CATPPUCCIN_DIR/catppuccin.tmux"
run-shell "$CPU_DIR/cpu.tmux"
run-shell "$BATTERY_DIR/battery.tmux"
EOF

# Usuń wcześniejszy wpis dodany przez ten skrypt, jeśli istnieje.
sed -i "\|$MANAGED_CONF|d" "$TMUX_CONF" 2>/dev/null || true

cat >> "$TMUX_CONF" <<EOF

# Managed by tmux Catppuccin setup
set -g escape-time 10
set -g focus-events on
set -g mouse on
set -g default-terminal "tmux-256color"
set -sa terminal-features ",tmux-256color:RGB"

source-file "$MANAGED_CONF"
EOF

printf 'Konfiguracja tmux została zainstalowana.\n'

if command -v tmux >/dev/null 2>&1 && tmux has-session 2>/dev/null; then
    tmux source-file "$TMUX_CONF"
    printf 'Aktywna konfiguracja tmux została przeładowana.\n'
else
    printf 'Uruchom tmux, aby zastosować konfigurację.\n'
fi
