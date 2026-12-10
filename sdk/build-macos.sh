#!/bin/sh
# build-macos.sh: the OO-2 SDK's macOS archive, oo2-sdk-<version>-macos-universal.tar.gz: every tool a universal
# binary (arm64 and x86_64), for macOS 11 and later. Run on a Mac.
#
#   sdk/build-macos.sh [--out DIR] [--without-emulator]
#
# Needs Xcode's Command Line Tools (cc, make, lipo, git, curl, python3) and CMake 3.19 or later (from cmake.org or
# Homebrew); not Docker. DIR (default build/sdk in this checkout) gets the archive, its .sha256 and the build's log.
# The sources come by sdk/pins (stage.sh), from the repositories beside this checkout or from GitHub.
# --without-emulator leaves the command-line emulator out (its VERSION.txt then says so): only for a Mac where it
# doesn't build. CMake is the first on PATH (cmake.org's app: put its Contents/bin on PATH; or Homebrew's).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
out=$here/../build/sdk
if [ "${1:-}" = --out ]; then out=$2; shift 2; fi
[ "$(uname -s)" = Darwin ] || { echo "build-macos.sh: this is for a Mac" >&2; exit 2; }
for t in cc make lipo git curl python3 cmake; do
    command -v $t > /dev/null || { echo "build-macos.sh: no $t" >&2; exit 1; }
done
mkdir -p "$out"
out=$(cd "$out" && pwd)
export COPYFILE_DISABLE=1               # (no ._ files in the archive)

stage=$(mktemp -d "${TMPDIR:-/tmp}/oo2-sdk-stage.XXXXXX")
trap 'rm -rf "$stage"' EXIT
sh "$here/stage.sh" "$stage/ctx"
echo "== macos-universal: $out/macos-universal.log"
if ! sh "$stage/ctx/sdk/make-sdk.sh" "$stage/ctx" macos-universal "$out" "$@" > "$out/macos-universal.log" 2>&1; then
    tail -30 "$out/macos-universal.log"
    echo "build-macos.sh: failed (the log: $out/macos-universal.log)" >&2
    exit 1
fi
for b in "$stage/ctx/work/"oo2-sdk-*/bin/*; do
    file "$b" | grep -q Mach-O && printf '%-14s %s\n' "$(basename "$b")" "$(lipo -archs "$b")"
done
cat "$out"/oo2-sdk-*-macos-universal.tar.gz.sha256
