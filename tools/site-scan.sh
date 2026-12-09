#!/bin/sh
# site-scan.sh: the protected-material scan of a site build, before any deploy (ooe-6502's tools/release/romscan.py:
# any 64-byte run of a protected file in the build). Prints counts and the matching build files' names, never the
# protected files' contents. Compare the count with the last deploy's: a new match stops the deploy.
#
#   tools/site-scan.sh TAG DIST [OUT]
#
# PROTECTED names the folder of protected files (kept outside this repository; it is never listed or opened);
# OOE_REPO an ooe-6502 checkout (default: a sibling of this repository). OUT defaults to ./scan. A control file, the
# OO-2 kit's own bios.rom, must match: if it doesn't, or anything is missing, it fails (exit 1) before any count.
set -eu
tag=$1 root=$(cd "$2" && pwd) out=${3:-scan}
here=$(cd "$(dirname "$0")/.." && pwd)
repo=${OOE_REPO:-$here/../ooe-6502}
: "${PROTECTED:?PROTECTED names the protected files' folder}"
test -d "$PROTECTED" || { echo "site-scan: PROTECTED isn't a folder" >&2; exit 1; }
test -f "$repo/oo2/0.12/bios.rom" || { echo "site-scan: $repo has no oo2/0.12/bios.rom, the control (an old checkout? set OOE_REPO to a current one)" >&2; exit 1; }
mkdir -p "$out/ctl"
ln -sf "$repo/oo2/0.12/bios.rom" "$out/ctl/CONTROL-bios.rom"
find -L "$PROTECTED" -type f -print0 > "$out/$tag.list"
printf '%s\0' "$out/ctl/CONTROL-bios.rom" >> "$out/$tag.list"
python3 -I "$repo/tools/release/romscan.py" "$out/$tag.list" "$root" > "$out/$tag.raw" || { echo "site-scan: the scan failed" >&2; exit 1; }
c=$(grep -c 'CONTROL-bios.rom$' "$out/$tag.raw" || true)
[ "$c" -gt 0 ] || { echo "site-scan: the control didn't match: the scan didn't work" >&2; exit 1; }
grep '^HIT' "$out/$tag.raw" | grep -v 'CONTROL-bios.rom$' | sed "s#$root/##g" | sort > "$out/$tag.hits" || true
echo "$tag: files $(tr -cd '\0' < "$out/$tag.list" | wc -c), control $(grep -c 'CONTROL-bios.rom$' "$out/$tag.raw"), matches $(wc -l < "$out/$tag.hits")"
