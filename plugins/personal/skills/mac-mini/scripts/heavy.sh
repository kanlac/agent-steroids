#!/bin/bash
# Host-wide queue for CPU-heavy jobs. Normal jobs: FIFO by priority, one slot per worktree,
# each slot gets HEAVY_WORKERS processes. Deploys use their own reserved slot.
# Free disk below HEAVY_WARN_FREE_GB (default 15) only prints a warning; below HEAVY_MIN_FREE_GB (default 3)
# a job waits for its slot.
[ -n "${HEAVY_HELD:-}" ] && exec "$@"
D=${HEAVY_DIR:-$HOME/.local/state/mac-mini/heavy}; mkdir -p "$D/queue"
W=3
free_stale() { p=$(cat "$1/pid" 2>/dev/null); [ -n "$p" ] && ! kill -0 "$p" 2>/dev/null && rm -rf "${1:?}"; }
if [ "${HEAVY_RESERVED:-}" = deploy ]; then
  while :; do
    if mkdir "$D/slotdeploy" 2>/dev/null; then
      echo $$ > "$D/slotdeploy/pid"; trap 'rm -rf "$D/slotdeploy"' EXIT
      HEAVY_HELD=1 "$@"; exit $?
    fi
    free_stale "$D/slotdeploy"; sleep 20
  done
fi
SLOTS="1 2"
MIN_GB=${HEAVY_MIN_FREE_GB:-3}; WARN_GB=${HEAVY_WARN_FREE_GB:-15}; warned=; told=
OWNER=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
OH=$(printf '%s' "$OWNER" | shasum | cut -c1-12)
# Priority 0-9, lower runs first; an orchestrator may set it per worktree in $D/priority ("<worktree-name> <n>").
PRI=$(awk -v n="$(basename "$OWNER")" '$1==n{print $2}' "$D/priority" 2>/dev/null); PRI=${PRI:-5}
Q="$D/queue/$PRI-$(date +%s)-$OH-$$"; touch "$Q"; trap 'rm -f "$Q"' EXIT
while :; do
  for f in "$D"/queue/*; do [ -e "$f" ] && ! kill -0 "${f##*-}" 2>/dev/null && rm -f "$f"; done
  for s in "$D"/slot[0-9]*; do [ -d "$s" ] && free_stale "$s"; done
  held=$(cat "$D"/slot[0-9]*/owner 2>/dev/null)
  first=$(ls "$D/queue" | sort | while read -r f; do
    o=$(echo "$f" | cut -d- -f3); printf '%s\n' "$held" | grep -qx "$o" || { echo "$f"; break; }; done)
  # Nobody else waits: a worktree may take an extra slot, but one slot always stays open for newcomers.
  if [ -z "$first" ]; then
    nfree=0; for s in $SLOTS; do [ -d "$D/slot$s" ] || nfree=$((nfree+1)); done
    [ "$nfree" -ge 2 ] && first=$(ls "$D/queue" | sort | head -1)
  fi
  if [ "$first" = "${Q##*/}" ]; then
    gb=$(df -k / | awk 'NR==2{print int($4/1048576)}')
    if [ "$gb" -lt "$MIN_GB" ]; then
      [ -z "$warned" ] && echo "heavy.sh: only ${gb} GiB free (< ${MIN_GB}); waiting for disk" >&2 && warned=$(date +%s)
      # A silent wait is never noticed: give up after HEAVY_DISK_WAIT_MIN minutes so the caller sees a failure.
      if [ $(( $(date +%s) - warned )) -ge $(( ${HEAVY_DISK_WAIT_MIN:-10} * 60 )) ]; then
        echo "heavy.sh: NOT RUN: disk stayed below ${MIN_GB} GiB (${gb} GiB free) for ${HEAVY_DISK_WAIT_MIN:-10} min; free space and run again" >&2
        exit 75
      fi
      sleep 30; continue
    fi
    [ "$gb" -lt "$WARN_GB" ] && [ -z "$told" ] && echo "heavy.sh: WARNING: only ${gb} GiB free (< ${WARN_GB}); running anyway, tell Kan in your report" >&2 && told=1
    for s in $SLOTS; do
      if mkdir "$D/slot$s" 2>/dev/null; then
        echo $$ > "$D/slot$s/pid"; echo "$OH" > "$D/slot$s/owner"; rm -f "$Q"
        trap 'rm -rf "$D/slot'$s'"' EXIT
        HEAVY_HELD=1 HEAVY_WORKERS=$W PYTEST_XDIST_AUTO_NUM_WORKERS=$W "$@"; exit $?
      fi
    done
  fi
  sleep 10
done
