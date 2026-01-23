#!/bin/bash

mkdir -p ~/.config/tmux/plugins/catppuccin
git clone -b v2.1.0 https://github.com/catppuccin/tmux.git ~/.config/tmux/plugins/catppuccin/tmux
echo "run ~/.config/tmux/plugins/catppuccin/tmux/catppuccin.tmux" >> ~/.tmux.conf

cat >> ~/.tmux.conf << 'EOL'
set-option -sg escape-time 10
set-option -g focus-events on
set-option escape-time 10
set-option focus-events on
set -g default-terminal "tmux-256color"
set-option -sa terminal-features ',tmux-256color:RGB'

# Options to make tmux more pleasant
set -g mouse on
set -g default-terminal "tmux-256color"

set -ogq @catppuccin_window_left_separator " "
set -ogq @catppuccin_window_right_separator " "
set -ogq @catppuccin_window_number_position "right"
set -ogq @catppuccin_window_middle_separator "  "
set -ogq @catppuccin_window_default_text "#W"
set -ogq @catppuccin_window_current_text "#W"
set -ogq @catppuccin_window_text "#W"

# Configure the catppuccin plugin
set -g @catppuccin_flavor "mocha" # latte, frappe, macchiato, or mocha
set -g @catppuccin_window_status_style "rounded" # basic, rounded, slanted, custom, or none

# Load catppuccin
run ~/.config/tmux/plugins/catppuccin/tmux/catppuccin.tmux
# For TPM, instead use `run ~/.config/tmux/plugins/tmux/catppuccin.tmux`

# Make the status line pretty and add some modules
set -g status-right-length 100
set -g status-left-length 100
set -g status-left ""
set -g status-right "#{E:@catppuccin_status_application}"
set -agF status-right "#{E:@catppuccin_status_cpu}"
set -ag status-right "#{E:@catppuccin_status_session}"
set -ag status-right "#{E:@catppuccin_status_uptime}"
set -agF status-right "#{E:@catppuccin_status_battery}"

run ~/.config/tmux/plugins/tmux-plugins/tmux-cpu/cpu.tmux
run ~/.config/tmux/plugins/tmux-plugins/tmux-battery/battery.tmux
# Or, if using TPM, just run TPM
EOL
