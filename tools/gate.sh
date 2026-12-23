#!/bin/sh
# gate.sh: one heavy check at a time on a machine (tools/README.md). LOG gets the command's output and a last
# line "exit N"; judge the run by that line and the log's own result, not by this script's exit code.
#
#   tools/gate.sh LOG CMD [ARG...]
#   tools/gate.sh --host NAME [--sync PATH]... LOG CMD [ARG...]
#
# The run gets SOURCE_DATE_EPOCH, the fixed test time (2026-12-04 12:00:00 UTC), unless it is already set: every
# host tool that stamps a time uses it in place of the clock, so no gate, bench or profile sees the wall clock
# (oocs#24). A test about dates sets its own clock.
#
# Without --host the run is here, under this machine's lock. With --host it is on NAME, under NAME's own lock
# (oocs#37): the current directory's git worktree (with its repository's .git), this script's tools/ and each
# --sync PATH are copied to NAME, at the same paths under its root folder, build output left out; then CMD runs
# there in a container of this session's image, with the host's Docker, and its output streams back into LOG.
# The host names, the image and the root folder are local settings, in ${OOCS_HOSTS:-~/.config/oocs/hosts.env};
# tools/README.md says what goes in it.
set -u
SOURCE_DATE_EPOCH=${SOURCE_DATE_EPOCH:-1796385600}
export SOURCE_DATE_EPOCH
if [ "${1:-}" != --host ]; then
    log=$1; shift
    lock=${XDG_CACHE_HOME:-$HOME/.cache}/oocs/gate.lock
    mkdir -p "$(dirname "$lock")" "$(dirname "$log")"
    flock "$lock" "$@" > "$log" 2>&1
    s=$?
    echo "exit $s" >> "$log"
    exit $s
fi

# --host: after the arguments are read, everything goes into LOG, which ends with "exit N" as above.
host=${2:-} syncs=
shift 2 2> /dev/null || set --
while [ "${1:-}" = --sync ] && [ $# -ge 2 ]; do
    syncs="$syncs
$2"
    shift 2
done
if [ -z "$host" ] || [ $# -lt 2 ]; then
    echo "usage: tools/gate.sh [--host NAME [--sync PATH]...] LOG CMD [ARG...]" >&2
    exit 2
fi
log=$1; shift
mkdir -p "$(dirname "$log")"
exec > "$log" 2>&1
fail() { echo "gate.sh: $*"; echo "exit 2"; exit 2; }
here=$(cd "$(dirname "$0")/.." && pwd)
conf=${OOCS_HOSTS:-$HOME/.config/oocs/hosts.env}
case $host in *[!a-z0-9_]*) fail "--host $host: a NAME is lower-case letters, digits and _" ;; esac
[ -r "$conf" ] || fail "no $conf (tools/README.md)"
. "$conf"
eval "dest=\${host_$host:-}"
[ -n "$dest" ] || fail "no host_$host in $conf"
[ -n "${GATE_IMAGE:-}" ] || fail "no GATE_IMAGE in $conf"
rootname=${GATE_ROOT:-oocs-gate}
ssh="ssh -o BatchMode=yes"
case $(pwd)/ in "$HOME"/*) ;; *) fail "the current directory is not under $HOME" ;; esac

# q WORD: WORD quoted for a POSIX shell.
q() { printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"; }

# What to copy: the worktree (or the current directory, outside git), its repository's .git, our tools/, --sync's.
top=$(git rev-parse --show-toplevel 2> /dev/null) || top=$(pwd)
common=$(cd "$top" && git rev-parse --path-format=absolute --git-common-dir 2> /dev/null) || common=
case $common in "$top"/*) common= ;; esac
paths="$top
$here/tools${common:+
$common}$syncs"

# The host's lock, held for the whole run by one ssh: it prints "held ROOT" once it has the lock, and lets go when
# its stdin closes (at the end, or when this script dies, which closes the pipe).
tmp=$(mktemp -d "${TMPDIR:-/tmp}/gate-host.XXXXXX")
mkfifo "$tmp/in" "$tmp/out"
$ssh "$dest" "mkdir -p $(q "$rootname") && cd $(q "$rootname") &&
    flock gate.lock sh -c 'echo \"held \$PWD\"; exec cat > /dev/null'" < "$tmp/in" > "$tmp/out" &
holder=$!
exec 3> "$tmp/in" 4< "$tmp/out"
cleanup() { exec 3>&- 4<&-; wait "$holder" 2> /dev/null; rm -f "$tmp/in" "$tmp/out"; rmdir "$tmp"; }
read -r word root <&4 || word=
if [ "$word" != held ] || [ -z "$root" ]; then cleanup; fail "could not take $host's lock"; fi
name=oocs-gate-$(id -u)-$$
trap '$ssh "$dest" docker kill "$name" > /dev/null 2>&1; cleanup; echo "exit 130"; exit 130' INT TERM HUP

# Copy. Real directories of build output and node_modules are left out (this CPU's, or rebuilt there); a symlink
# of those names is copied as a link. --delete keeps each copy what is here, but never deletes what is left out,
# so the host's own builds and node_modules stay.
echo "$paths" | while IFS= read -r p; do
    [ -n "$p" ] || continue
    p=$(cd "$(dirname "$p")" && echo "$(pwd)/$(basename "$p")") || exit 1
    case $p in "$HOME"/*) ;; *) echo "gate.sh: $p is not under $HOME"; exit 1 ;; esac
    if [ -d "$p" ] && [ ! -L "$p" ]; then src=$p/; else src=$p; fi
    rsync -a --delete --mkpath -e "$ssh" \
        --exclude=build/ --exclude='build-*/' --exclude=.build/ --exclude=node_modules/ --exclude=__pycache__/ \
        --exclude='*.o' "$src" "$dest:$root$p" || exit 1
done
s=$?
if [ $s -ne 0 ]; then cleanup; fail "copying to $host failed"; fi

# Run. The image is pulled when missing (GATE_PULL_CONFIG: the host's Docker config for its registry); the gate's
# own image is built from it by tools/gate-host.Dockerfile (what the gates need that the image lacks), named for
# the two, so a change to either makes a new one. The root folder's $HOME is mounted at $HOME, the user is ours, and
# the image's hostpath maps a workspace path to the host's, for a bind mount by a docker run inside CMD.
df=$root$here/tools/gate-host.Dockerfile
remote="set -e
image=$(q "$GATE_IMAGE")
docker image inspect \"\$image\" > /dev/null 2>&1 ||
    ${GATE_PULL_CONFIG:+DOCKER_CONFIG=$GATE_PULL_CONFIG} docker pull -q \"\$image\" > /dev/null
tag=oocs-gate:\$( (docker image inspect -f '{{.Id}}' \"\$image\"; cat $(q "$df")) | sha256sum | cut -c1-12)
docker image inspect \"\$tag\" > /dev/null 2>&1 ||
    docker build -q -t \"\$tag\" --build-arg BASE=\"\$image\" - < $(q "$df") > /dev/null
echo \"gate.sh: on $host, in \$tag\"
exec docker run --rm --name $name -u $(id -u):$(id -g) \\
    --group-add \"\$(stat -c %g /var/run/docker.sock)\" -v /var/run/docker.sock:/var/run/docker.sock \\
    -v $(q "$root$HOME"):$(q "$HOME") -e HOME=$(q "$HOME") -w $(q "$(pwd)") \\
    -e SOURCE_DATE_EPOCH=$SOURCE_DATE_EPOCH -e HOST_WORKSPACE=$(q "$root$HOME/workspace") \\
    -e HOSTPATH=/usr/local/bin/hostpath \"\$tag\""
for a in "$@"; do remote="$remote $(q "$a")"; done
$ssh -n "$dest" "$remote"
s=$?
cleanup
echo "exit $s"
exit $s
