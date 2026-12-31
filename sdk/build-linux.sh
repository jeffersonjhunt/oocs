#!/bin/sh
# build-linux.sh: the OO-2 SDK's Linux archives, each built in manylinux_2_28 (linux.Dockerfile, glibc 2.28) by Docker, for its
# own architecture (by buildx; another architecture's runs under emulation).
#
#   sdk/build-linux.sh [--out DIR] [PLATFORM...]
#
# PLATFORM is linux-x86_64 or linux-arm64 (both by default). DIR (default build/sdk in this checkout) gets each
# oo2-sdk-<version>-<platform>.tar.gz, its .sha256 and its build's log. The sources come by sdk/pins (stage.sh).
# Every build is from nothing (--no-cache): a result kept in the Docker host's cache from another day's build of the
# same pins would otherwise be given back, as it was on a build host for the first runner runs (oocs issue 75).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
# the build images, by digest: manylinux_2_28 (glibc 2.28, GCC 14, CMake 4) as of 2026-12-09
X86_64_IMAGE=quay.io/pypa/manylinux_2_28_x86_64@sha256:0f9ea13290d1f6b5c77cffbade29e127b0b1905a240afa4d79a18f5276c1a08d
ARM64_IMAGE=quay.io/pypa/manylinux_2_28_aarch64@sha256:dfe4867a17a887bb249f5a293a001e063c4a2a28b063b1a3a6d72f479cada460
out=$here/../build/sdk
if [ "${1:-}" = --out ]; then out=$2; shift 2; fi
[ $# -gt 0 ] || set -- linux-x86_64 linux-arm64
mkdir -p "$out"
out=$(cd "$out" && pwd)

stage=$(mktemp -d "${TMPDIR:-/tmp}/oo2-sdk-stage.XXXXXX")
trap 'rm -rf "$stage"' EXIT
sh "$here/stage.sh" "$stage/ctx"
echo work > "$stage/ctx/.dockerignore"

for p in "$@"; do
    case $p in
        linux-x86_64) arch=linux/amd64 base=$X86_64_IMAGE ;;
        linux-arm64) arch=linux/arm64 base=$ARM64_IMAGE ;;
        *) echo "build-linux.sh: no platform $p" >&2; exit 2 ;;
    esac
    echo "== $p ($arch): $out/$p.log"
    if ! docker buildx build --no-cache --platform "$arch" --build-arg "PLATFORM=$p" --build-arg "BASE=$base" --progress plain \
            -f "$here/linux.Dockerfile" --output "type=local,dest=$out" "$stage/ctx" > "$out/$p.log" 2>&1; then
        tail -30 "$out/$p.log"
        echo "build-linux.sh: $p failed (the log: $out/$p.log)" >&2
        exit 1
    fi
    cat "$out"/oo2-sdk-*-"$p".tar.gz.sha256
done
