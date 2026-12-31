#!/bin/sh
# stage.sh: gather what an OO-2 SDK is built from, by sdk/pins, into one folder that a build (make-sdk.sh) reads and
# nothing else: each repository's source at its pin (by `git archive`, never a checkout), the released OODOS card
# (fetched and checked against both of its sha256s), and the SDK's own files.
#
#   sdk/stage.sh STAGE
#
# STAGE gets src/oocc, src/oodos, src/oofs, src/ooe-6502 and src/oogs, card/oodos2-<v>.img, sdk/ (this folder, with oocs's
# TRADEMARKS.md) and PINS (the pins, with each commit's date and subject). The repositories are read from REPOS
# (default: the folder holding this oocs checkout's main repository), or each from its own variable: OOCC_REPO,
# OODOS_REPO, OOFS_REPO, OOE6502_REPO, OOGS_REPO.
# A repository that isn't there is cloned, bare, into the cache, from the first of: SIBLING_URL (where the
# repositories are; NAME is put after it); the job's own forge, in a job on the fleet's Actions runner (its
# GITHUB_SERVER_URL and the owner's part of GITHUB_REPOSITORY, read there with no login); GitHub. Each pin must be
# on its repository's main (origin/main where there is one). Downloads are cached in
# ${XDG_CACHE_HOME:-~/.cache}/oocs/sdk.
set -eu

[ $# -eq 1 ] || { echo "usage: sdk/stage.sh STAGE" >&2; exit 2; }
here=$(cd "$(dirname "$0")" && pwd)
stage=$1
. "$here/pins.sh"

common=$(git -C "$here" rev-parse --path-format=absolute --git-common-dir 2>/dev/null || true)
REPOS=${REPOS:-$(cd "$(dirname "${common:-$here/../.git}")/.." && pwd)}
cache=${XDG_CACHE_HOME:-$HOME/.cache}/oocs/sdk
mkdir -p "$cache"

rm -rf "$stage"
mkdir -p "$stage/src" "$stage/card"
stage=$(cd "$stage" && pwd)
: > "$stage/PINS"

# repo NAME PIN DIR: the source of NAME at PIN into src/NAME
repo() {
    name=$1 pin=$2 dir=$3
    if ! git -C "$dir" rev-parse --git-dir > /dev/null 2>&1; then
        dir=$cache/$name.git
        if [ ! -d "$dir" ]; then
            if [ -n "${SIBLING_URL:-}" ]; then
                url=${SIBLING_URL%/}/$name
            elif [ -n "${GITHUB_SERVER_URL:-}" ] && [ -n "${GITHUB_REPOSITORY:-}" ]; then
                url=$GITHUB_SERVER_URL/${GITHUB_REPOSITORY%/*}/$name.git
            else
                url=https://github.com/jeffersonjhunt/$name
            fi
            echo "stage: $name: no repository here; cloning $url" >&2
            GIT_TERMINAL_PROMPT=0 git clone -q --bare "$url" "$dir"
        fi
        git -C "$dir" fetch -q origin '+refs/heads/main:refs/heads/main' 2>/dev/null || true
    fi
    g="git -c safe.directory=* -C $dir"
    $g cat-file -e "$pin^{commit}" 2>/dev/null || { echo "stage: $name: no commit $pin in $dir (fetch it)" >&2; exit 1; }
    main=refs/remotes/origin/main
    $g rev-parse -q --verify "$main" > /dev/null || main=refs/heads/main
    $g merge-base --is-ancestor "$pin" "$main" || { echo "stage: $name: $pin isn't on $main" >&2; exit 1; }
    mkdir -p "$stage/src/$name"
    $g archive --format=tar "$pin" | tar -x -C "$stage/src/$name"
    printf '%-9s %s  %s\n' "$name" "$pin" "$($g log -1 --format='%cs %s' "$pin")" >> "$stage/PINS"
}

repo oocc "$OOCC_PIN" "${OOCC_REPO:-$REPOS/oocc}"
repo oodos "$OODOS_PIN" "${OODOS_REPO:-$REPOS/oodos}"
repo oofs "$OOFS_PIN" "${OOFS_REPO:-$REPOS/oofs}"
repo ooe-6502 "$OOE6502_PIN" "${OOE6502_REPO:-$REPOS/ooe-6502}"
repo oogs "$OOGS_PIN" "${OOGS_REPO:-$REPOS/oogs}"
[ -f "$stage/src/ooe-6502/$KIT/MANIFEST" ] || { echo "stage: ooe-6502 has no kit $KIT" >&2; exit 1; }

# The card: the pinned one, checked by both sums. latest.json is read only to say that it names another card (a
# newer one out, or an older one while the pin's is released but not yet published); it never stops the build.
sum() { if command -v sha256sum > /dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }
gz=$cache/$(basename "$CARD_URL")
if [ ! -f "$gz" ] || [ "$(sum "$gz")" != "$CARD_GZ_SHA256" ]; then
    curl -fsSL -o "$gz.part" "$CARD_URL"
    mv "$gz.part" "$gz"
fi
[ "$(sum "$gz")" = "$CARD_GZ_SHA256" ] || { echo "stage: $CARD_URL: its sha256 isn't the pin's" >&2; exit 1; }
img=$stage/card/$(basename "$CARD_URL" .gz)
gzip -dc "$gz" > "$img"
[ "$(sum "$img")" = "$CARD_IMG_SHA256" ] || { echo "stage: $img: its sha256 isn't the pin's" >&2; exit 1; }
latest=$(curl -fsSL "$CARD_LATEST" 2>/dev/null | tr -d ' \n' | sed -n 's/.*"version":"\([^"]*\)".*/\1/p' || true)
if [ -z "$latest" ]; then
    echo "stage: couldn't read $CARD_LATEST; building with the pinned card, OODOS $CARD_VERSION" >&2
elif [ "$latest" != "$CARD_VERSION" ]; then
    echo "stage: note: latest.json names OODOS $latest; the pin is $CARD_VERSION, built with" >&2
fi
printf '%-9s %s  %s\n' card "$CARD_IMG_SHA256" "OODOS $CARD_VERSION, $(basename "$img") (kit $KIT)" >> "$stage/PINS"

mkdir -p "$stage/sdk"
cp -R "$here/." "$stage/sdk/"
cp "$here/../TRADEMARKS.md" "$stage/sdk/TRADEMARKS.md"   # the names' and logos' (oocs docs/licensing.md)
echo "stage: $stage"
cat "$stage/PINS"
