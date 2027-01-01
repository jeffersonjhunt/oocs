#!/bin/sh
# make-sdk.sh: build one OO-2 SDK archive from a staged folder (sdk/stage.sh), on the machine it is for: Linux (in
# build-linux.sh's container) or macOS (build-macos.sh, universal binaries). Needs a C and C++ compiler, make, CMake
# 3.19 or later, and python3 (for oodos's card maker and font tool, run once
# here to check them).
#
#   sh make-sdk.sh STAGE PLATFORM OUT [--without-emulator]
#
# PLATFORM is linux-x86_64, linux-arm64 or macos-universal. OUT gets oo2-sdk-<version>-<platform>.tar.gz and its
# .sha256. The work is done in STAGE/work. --without-emulator leaves the command-line emulator out (for a platform
# where it doesn't build); the archive's VERSION.txt then says so.
set -eu

[ $# -ge 3 ] || { echo "usage: make-sdk.sh STAGE PLATFORM OUT [--without-emulator]" >&2; exit 2; }
stage=$(cd "$1" && pwd)
platform=$2
mkdir -p "$3"
out=$(cd "$3" && pwd)
emulator=yes
[ "${4:-}" = --without-emulator ] && emulator=no
here=$stage/sdk
. "$here/pins.sh"

case $platform in
    linux-x86_64|linux-arm64|macos-universal) ;;
    *) echo "make-sdk.sh: no platform $platform" >&2; exit 2 ;;
esac
jobs=${JOBS:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)}
name=oo2-sdk-$SDK_VERSION-$platform
work=$stage/work
sdk=$work/$name
rm -rf "$work"
mkdir -p "$work" "$sdk"
src=$stage/src
short() { printf '%.7s' "$1"; }

# On macOS each C tool is built once for each architecture and joined by lipo; elsewhere once, by cc.
if [ "$(uname -s)" = Darwin ]; then
    archs="$(uname -m) $( [ "$(uname -m)" = arm64 ] && echo x86_64 || echo arm64)"     # this Mac's first: it runs oocc
    export MACOSX_DEPLOYMENT_TARGET=${MACOSX_DEPLOYMENT_TARGET:-11.0}
else
    archs=native
fi
ccfor() { if [ "$1" = native ]; then echo cc; else echo "cc -arch $1"; fi; }
join() {        # join OUT FILE...: one binary from each architecture's
    o=$1; shift
    if [ $# -eq 1 ]; then cp "$1" "$o"; else lipo -create -output "$o" "$@"; fi
}

echo "== oocc $(short "$OOCC_PIN")"
for a in $archs; do
    rm -rf "$work/oocc-$a"
    cp -R "$src/oocc" "$work/oocc-$a"
    make -C "$work/oocc-$a" -j"$jobs" bin CC="$(ccfor "$a")" BUILD_ID="Git $(short "$OOCC_PIN")" > "$work/oocc-$a.log" 2>&1 ||
        { tail -30 "$work/oocc-$a.log"; exit 1; }
done
oocc=$work/oocc-$(echo $archs | cut -d' ' -f1)
make -C "$oocc" -j"$jobs" lib > "$work/oocc-lib.log" 2>&1 || { tail -30 "$work/oocc-lib.log"; exit 1; }
mkdir -p "$sdk/bin"
for t in cc65 ca65 ld65 cl65 ar65 od65; do
    set --
    for a in $archs; do set -- "$@" "$work/oocc-$a/bin/$t"; done
    join "$sdk/bin/$t" "$@"
done
for d in include asminc lib cfg; do cp -R "$oocc/$d" "$sdk/$d"; done

echo "== os.h and os.lib, oodos $(short "$OODOS_PIN")"
make -C "$src/oodos/oodos2/lib" oslib OOCC="$oocc" LIBOUT="$work/oslib" > "$work/oslib.log" 2>&1 ||
    { tail -30 "$work/oslib.log"; exit 1; }
cp "$src/oodos/oodos2/include/os.h" "$sdk/include/os.h"
cp "$src/oodos/oodos2/include/os.inc" "$sdk/asminc/os.inc"
cp "$work/oslib/os.lib" "$sdk/lib/os.lib"

# OOGS by its own Makefile, given this oocc (OOCC) and the staged oodos (OODOS_SRC: the Makefile would otherwise
# take oodos by git archive, which it needs only to build an oocc of its own)
echo "== oogs.lib, oogs-muldiv.lib and gs.h, oogs $(short "$OOGS_PIN")"
make -C "$src/oogs" BUILD="$work/oogs" OOCC="$oocc" OODOS_SRC="$src/oodos" all > "$work/oogs.log" 2>&1 ||
    { tail -30 "$work/oogs.log"; exit 1; }
cp "$work/oogs/oogs.lib" "$sdk/lib/oogs.lib"
cp "$work/oogs/oogs-muldiv.lib" "$sdk/lib/oogs-muldiv.lib"
cp "$src/oogs/include/gs.h" "$sdk/include/gs.h"
mkdir -p "$sdk/include/gs"
cp "$src/oogs/include/gs/"*.h "$sdk/include/gs/"

echo "== oofs $(short "$OOFS_PIN")"
for a in $archs; do
    rm -rf "$work/oofs-$a"
    cp -R "$src/oofs" "$work/oofs-$a"
    stack=
    [ "$a" = native ] && cc --version 2>/dev/null | grep -qi gcc && stack=-Wstack-usage=256
    make -C "$work/oofs-$a" -j"$jobs" VARIANT=rel STACK="$stack" CC="$(ccfor "$a")" \
        build/rel/mkfs.oofs build/rel/fsck.oofs build/rel/oofs > "$work/oofs-$a.log" 2>&1 ||
        { tail -30 "$work/oofs-$a.log"; exit 1; }
done
for t in mkfs.oofs fsck.oofs oofs; do
    set --
    for a in $archs; do set -- "$@" "$work/oofs-$a/build/rel/$t"; done
    join "$sdk/bin/$t" "$@"
done

if [ $emulator = yes ]; then
    echo "== the emulator, ooe-6502 $(short "$OOE6502_PIN")"
    set -- -DCMAKE_BUILD_TYPE=Release -DEMU_BUILD_TESTS=OFF
    [ "$archs" = native ] || set -- "$@" "-DCMAKE_OSX_ARCHITECTURES=$(echo $archs | tr ' ' ';')"
    { cmake -S "$src/ooe-6502" -B "$work/emu" "$@" &&
      cmake --build "$work/emu" --target emulator -j"$jobs"; } > "$work/emu.log" 2>&1 || {
        tail -30 "$work/emu.log"
        [ "$archs" = native ] || echo "make-sdk.sh: the emulator didn't build; --without-emulator builds the rest" >&2
        exit 1
    }
    cp "$work/emu/apps/emu/emulator" "$sdk/bin/ooe-emulator"
fi

echo "== the kit $KIT, the card, the tools"
mkdir -p "$sdk/share/oo2/kit/$KIT" "$sdk/share/oo2/card" "$sdk/share/oo2/tools"
cp "$src/ooe-6502/$KIT/"* "$sdk/share/oo2/kit/$KIT/"
card=$(cd "$stage/card" && ls *.img)
cp "$stage/card/$card" "$sdk/share/oo2/card/$card"
(cd "$sdk/share/oo2/card" && echo "$CARD_IMG_SHA256  $card" > "$card.sha256")
cp "$src/oodos/tools/mkcard.py" "$sdk/share/oo2/tools/mkcard.py"
cp "$src/oodos/tools/oo2font.py" "$sdk/share/oo2/tools/oo2font.py"
for f in oo2-mkcard oo2-run oo2-test oo2-font; do
    cp "$here/files/bin/$f" "$sdk/bin/$f"
    chmod 755 "$sdk/bin/$f"
done
cp "$here/files/README.txt" "$sdk/README.txt"
cat > "$sdk/share/oo2/sdk.conf" << EOF
# The SDK's own settings, read by oo2-run, oo2-mkcard and oo2-test.
VERSION=$SDK_VERSION
PLATFORM=$platform
KIT=$KIT
MACHINE=share/oo2/kit/$KIT/oo-2.machine
CARD=share/oo2/card/$card
EOF
{
    echo "OO-2 SDK $SDK_VERSION, $platform"
    echo
    echo "Built from (each a commit on its repository's main, https://github.com/jeffersonjhunt/<repository>):"
    echo
    cat "$stage/PINS"
    echo
    [ $emulator = yes ] || echo "This build has no command-line emulator (ooe-emulator): it didn't build on this platform yet."
} > "$sdk/VERSION.txt"

echo "== the licences"
L=$sdk/LICENSES
mkdir -p "$L/oocc" "$L/oodos" "$L/oofs" "$L/ooe-6502" "$L/oogs" "$L/kit" "$L/card" "$L/sdk"
cp "$here/LICENSE" "$L/sdk/LICENSE"
cp "$here/TRADEMARKS.md" "$L/TRADEMARKS.md"
cp "$src/oocc/LICENSE" "$L/oocc/LICENSE"
cp "$src/oocc/licenses/"* "$L/oocc/"
rm -f "$L/oocc/SDCC-tests_LICENSE" "$L/oocc/LCC-tests_LICENSE"     # (test inputs, not shipped)
cp "$src/oodos/LICENSE" "$L/oodos/LICENSE"
cp "$src/oofs/LICENSE" "$L/oofs/LICENSE"
cp "$src/oogs/LICENSE" "$L/oogs/LICENSE"
cp "$src/ooe-6502/LICENSE" "$L/ooe-6502/LICENSE"
cp "$src/ooe-6502/licenses/mos6502_LICENSE" "$src/ooe-6502/licenses/minimp3_LICENSE" \
   "$src/ooe-6502/licenses/gwbasic_LICENSE" "$L/ooe-6502/"
# ooe-6502's notice of the logo in its splash: TRADEMARKS.md, or LOGO-NOTICE.md at a pin before its rename (2026-12-10)
if [ -f "$src/ooe-6502/TRADEMARKS.md" ]; then cp "$src/ooe-6502/TRADEMARKS.md" "$L/ooe-6502/TRADEMARKS.md"
else cp "$src/ooe-6502/LOGO-NOTICE.md" "$L/ooe-6502/LOGO-NOTICE.md"; fi
cp "$src/ooe-6502/$KIT/LICENSE-CC-BY-SA-4.0.txt" "$L/kit/LICENSE-CC-BY-SA-4.0.txt"
cp "$src/oodos/oo2/font/README.md" "$L/card/FONT-README.md"
# The card's own licence files, as it carries them: OOBASIC's (and, on a card before OODOS 2.9, its font's), and
# from 2.9 each font family's in /System/Fonts, its licence and ABOUT.TXT (every file there but the fonts themselves)
tmp=$work/sysoof
python3 -I "$sdk/bin/oo2-mkcard" --get "SYSTEM.OOF=$tmp"
"$sdk/bin/oofs" "$tmp" cp ":System/Commands/LICENSE.TXT" "$L/card/OOBASIC-LICENSE.TXT"
if "$sdk/bin/oofs" "$tmp" ls System/Commands | grep -qx LICENSE-FONT.TXT; then
    "$sdk/bin/oofs" "$tmp" cp ":System/Commands/LICENSE-FONT.TXT" "$L/card/OOBASIC-LICENSE-FONT.TXT"
fi
if "$sdk/bin/oofs" "$tmp" ls System | grep -qx Fonts/; then
    "$sdk/bin/oofs" "$tmp" ls System/Fonts | sed -n 's|/$||p' | while IFS= read -r fam; do
        mkdir -p "$L/card/fonts/$fam" || exit 1
        "$sdk/bin/oofs" "$tmp" ls "System/Fonts/$fam" | grep -v -e '/$' -e '\.PSF$' | while IFS= read -r f; do
            "$sdk/bin/oofs" "$tmp" cp ":System/Fonts/$fam/$f" "$L/card/fonts/$fam/$f" || exit 1
        done || exit 1
    done
fi
rm -f "$tmp"
cp "$here/files/LICENSES.txt" "$L/README.txt"

echo "== a check: C programs built (one with GS), a font made, and a card with them, by the SDK itself"
cat > "$work/hello.c" << 'EOF'
#include <stdio.h>
#include <os.h>
int main(void) { struct os_version v; v.len = sizeof v; printf("hello %u\n", os_version(&v)); return 0; }
EOF
"$sdk/bin/cl65" -t oodos -O -o "$work/HELLO.816" "$work/hello.c" os.lib
cat > "$work/gshello.c" << 'EOF'
#include <gs.h>
int main(void) { return gs_init(GS_VERSION, 0) ? 1 : gs_shutdown(); }
EOF
"$sdk/bin/cl65" -t oodos -O -o "$work/GSHELLO.816" "$work/gshello.c" oogs.lib
"$sdk/bin/oo2-font" --quiet "$src/oodos/oodos2/fonts/fixed/8x13.bdf" "$work/FIXED.PSF"
python3 -I "$sdk/bin/oo2-mkcard" --command "HELLO=$work/HELLO.816" --command "GSHELLO=$work/GSHELLO.816" \
    --put "FIXED.PSF=$work/FIXED.PSF" "$work/hello.img"
python3 -I "$sdk/bin/oo2-mkcard" --base "$work/hello.img" --get "SYSTEM.OOF=$work/hello.oof"
"$sdk/bin/oofs" "$work/hello.oof" ls System/Commands | grep -q HELLO
"$sdk/bin/oofs" "$work/hello.oof" ls System/Commands | grep -q GSHELLO
"$sdk/bin/oofs" "$work/hello.oof" ls / | grep -q FIXED.PSF

# oo2_test_ooap_on: oo2-test --ooap starts the emulator with the OO-AP fitted, and without it the slot is empty. A
# program started on COM1 says what AP_INFO gives: the card's ID ($51) with the option, "no card" without it. (Not on
# a build with no emulator.) --timeout only bounds a step, for a platform built under emulation.
if [ $emulator = yes ]; then
    echo "== oo2_test_ooap_on: oo2-test --ooap fits the OO-AP, and without it there is none"
    cat > "$work/apinfo.c" << 'EOF'
#include <stdio.h>
#include <os.h>
int main(void)
{
    struct ap_info a;
    a.len = sizeof a;
    if (ap_info(&a) || !(a.flags & APF_CARD))
        printf("apinfo: no card\n");
    else
        printf("apinfo: card %X\n", a.id);
    return 0;
}
EOF
    "$sdk/bin/cl65" -t oodos -O -o "$work/APINFO.816" "$work/apinfo.c" os.lib
    python3 -I "$sdk/bin/oo2-mkcard" --command "APINFO=$work/APINFO.816" "$work/apinfo.img"
    printf '%s\n' 'fail apinfo: no card' 'wait SYSTEM:/> ' 'type APINFO\r' 'wait apinfo: card 51' > "$work/ooap-on.test"
    printf '%s\n' 'fail apinfo: card' 'wait SYSTEM:/> ' 'type APINFO\r' 'wait apinfo: no card' > "$work/ooap-off.test"
    python3 -I "$sdk/bin/oo2-test" --ooap --timeout 600 --transcript "$work/ooap-on.log" \
        "$work/apinfo.img" "$work/ooap-on.test"
    python3 -I "$sdk/bin/oo2-test" --timeout 600 --transcript "$work/ooap-off.log" \
        "$work/apinfo.img" "$work/ooap-off.test"
fi

echo "== the archive"
find "$sdk" -exec chmod u+w,go-w {} +
(cd "$work" && tar -czf "$out/$name.tar.gz" "$name")
(cd "$out" && if command -v sha256sum > /dev/null; then sha256sum "$name.tar.gz"; else shasum -a 256 "$name.tar.gz"; fi \
    > "$name.tar.gz.sha256")
cat "$out/$name.tar.gz.sha256"
