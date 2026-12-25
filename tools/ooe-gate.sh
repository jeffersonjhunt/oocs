#!/bin/sh
# ooe-gate.sh: an ooe-6502 build for other repos' checks to run against (oodos's tools/check.sh, oobasic's
# make test-oo2), made from a commit of ooe-6502 without touching a checkout, and kept per commit.
#
#   tools/ooe-gate.sh [COMMIT]     COMMIT defaults to ooe-6502's origin/main
#
# Prints the two settings the checks take:
#   EMU=<cache>/<sha>/src/components  OOE_6502_BUILD=<cache>/<sha>/build
# The cache is ${XDG_CACHE_HOME:-~/.cache}/oocs/ooe; OOE_REPO names the ooe-6502 checkout (default: a sibling
# of this repository). Only the test API's library is built, as oodos's README says.
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
repo=${OOE_REPO:-$here/../ooe-6502}
git() { command git -c safe.directory='*' -C "$repo" "$@"; }
# On a host (the gate tool's --host) there is no key for origin: the copy's refs are this machine's, as last fetched.
git fetch -q origin 2> /dev/null || echo "ooe-gate.sh: could not fetch origin; using it as last fetched" >&2
sha=$(git rev-parse --short=9 "${1:-origin/main}")
dir=${XDG_CACHE_HOME:-$HOME/.cache}/oocs/ooe/$sha
if [ ! -f "$dir/.built" ]; then
    mkdir -p "$dir/src"
    git archive "$sha" | tar -x -C "$dir/src"
    cmake -S "$dir/src" -B "$dir/build" -DCMAKE_BUILD_TYPE=Release -DEMU_SANITIZE=OFF > "$dir/configure.log" 2>&1
    cmake --build "$dir/build" --target emu_test_api -j "$(nproc 2>/dev/null || echo 4)" > "$dir/build.log" 2>&1
    touch "$dir/.built"
fi
echo "EMU=$dir/src/components OOE_6502_BUILD=$dir/build"
