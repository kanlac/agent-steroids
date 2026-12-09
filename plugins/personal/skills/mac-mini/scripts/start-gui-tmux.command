#!/bin/zsh
G=${GUI_STATE_DIR:-$HOME/.local/state/mac-mini/gui}; mkdir -p "$G"
tmux -L gui has-session -t gui 2>/dev/null || tmux -L gui new-session -d -s gui -n idle
echo started > "$G/started.txt"
exit
