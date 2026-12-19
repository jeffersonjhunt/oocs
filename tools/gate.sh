#!/bin/sh
# gate.sh: one heavy check at a time on this machine (tools/README.md). LOG gets the command's output and a last
# line "exit N"; judge the run by that line and the log's own result, not by this script's exit code.
#
#   tools/gate.sh LOG CMD [ARG...]
#
# The run gets SOURCE_DATE_EPOCH, the fixed test time (2026-12-04 12:00:00 UTC), unless it is already set: every
# host tool that stamps a time uses it in place of the clock, so no gate, bench or profile sees the wall clock
# (oocs#24). A test about dates sets its own clock.
set -u
SOURCE_DATE_EPOCH=${SOURCE_DATE_EPOCH:-1796385600}
export SOURCE_DATE_EPOCH
log=$1; shift
lock=${XDG_CACHE_HOME:-$HOME/.cache}/oocs/gate.lock
mkdir -p "$(dirname "$lock")" "$(dirname "$log")"
flock "$lock" "$@" > "$log" 2>&1
s=$?
echo "exit $s" >> "$log"
exit $s
