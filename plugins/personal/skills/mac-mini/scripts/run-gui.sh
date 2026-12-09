#!/bin/bash
# usage: run-gui.sh <command string>
# Runs a command that needs GUI permissions (Accessibility / Screen Recording / Apple events)
# inside the "gui" tmux server, which was started from Terminal.app so macOS attributes it to Terminal.
# Prints the command's output and exits with its exit code. Opens no Terminal windows after the first start.
set -u
HERE=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
G=${GUI_STATE_DIR:-$HOME/.local/state/mac-mini/gui}; mkdir -p "$G"
if ! tmux -L gui has-session -t gui 2>/dev/null; then
  rm -f "$G/started.txt"; open -a Terminal "$HERE/start-gui-tmux.command"
  for i in $(seq 1 20); do [ -f "$G/started.txt" ] && break; sleep 1; done
  tmux -L gui has-session -t gui 2>/dev/null || { echo "gui tmux failed to start" >&2; exit 90; }
fi
job=$(mktemp -d "$G/job.XXXXXX")
printf '%s\n' "$1" > "$job/cmd"
tmux -L gui new-window -d "bash $job/cmd > $job/out 2>&1; echo \$? > $job/rc"
while [ ! -f "$job/rc" ]; do sleep 1; done
cat "$job/out"; rc=$(cat "$job/rc"); rm -rf "${job:?}"; exit "$rc"
