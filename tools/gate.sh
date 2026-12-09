#!/bin/sh
# gate.sh: one heavy check at a time on this machine (tools/README.md). LOG gets the command's output and a last
# line "exit N"; judge the run by that line and the log's own result, not by this script's exit code.
#
#   tools/gate.sh LOG CMD [ARG...]
set -u
log=$1; shift
lock=${XDG_CACHE_HOME:-$HOME/.cache}/oocs/gate.lock
mkdir -p "$(dirname "$lock")" "$(dirname "$log")"
flock "$lock" "$@" > "$log" 2>&1
s=$?
echo "exit $s" >> "$log"
exit $s
