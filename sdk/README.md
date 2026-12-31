# The OO-2 SDK's build

The scripts that build the OO-2 SDK: one archive per platform, `oo2-sdk-<version>-<platform>.tar.gz` with its
`.sha256`, for `linux-x86_64`, `linux-arm64` and `macos-universal`. What a developer does with it is in
[docs/oo2-development.md](../docs/oo2-development.md).

## What it is built from

[`pins`](pins) names everything: the SDK's version, a commit on the `main` of each of oocc, oodos, oofs, ooe-6502
and oogs, the kit (`oo2/0.16`, from ooe-6502), and the released OODOS card by its URL and both sha256s. The sources
are taken by `git archive` at each pin, never from a checkout. The card is fetched and checked against both sums;
the assets site's `latest.json` is read only to note that it names another card: a newer one out, or an older one
while the pinned card is released but not yet published. It never stops the build.

| In the archive | From |
|---|---|
| `bin/cc65`, `ca65`, `ld65`, `cl65`, `ar65`, `od65`; `include/`, `asminc/`, `lib/`, `cfg/` | oocc: `make bin`, `make lib` |
| `include/os.h`, `asminc/os.inc`, `lib/os.lib` | oodos: `oodos2/include`, and `oodos2/lib`'s `make oslib` by that oocc |
| `share/oo2/tools/mkcard.py`, `oo2font.py` | oodos: `tools/mkcard.py`, `tools/oo2font.py` |
| `lib/oogs.lib`, `include/gs.h`, `include/gs/*.h` | oogs: its Makefile's `all`, by that oocc (`OOCC`) |
| `bin/mkfs.oofs`, `oofs`, `fsck.oofs` | oofs: its `build/rel` tools |
| `bin/ooe-emulator` | ooe-6502: `apps/emu`'s `emulator`, a Release build |
| `share/oo2/kit/oo2/0.16/` | ooe-6502: the kit's folder as committed |
| `share/oo2/card/` | the assets site: the pinned card, unzipped, and its sha256 |
| `bin/oo2-mkcard`, `oo2-run`, `oo2-test`, `oo2-font`, `README.txt` | here: [`files/`](files/) |
| `LICENSES/` | each part's licence and notices ([`files/LICENSES.txt`](files/LICENSES.txt) lists them) |
| `VERSION.txt` | the pins, with each commit's date and subject |

The OOCS livery and the OOE logo's files aren't in it. The logo is inside two things the archive carries, the kit's
ROM and the emulator's video card, and `LICENSES/ooe-6502/TRADEMARKS.md` says it is all rights reserved.
`LICENSES/TRADEMARKS.md`, this repository's, says the names and logos are One Off Endeavors, LLC's trademarks, and
`LICENSES/README.txt` begins with the products' statement ([docs/licensing.md](../docs/licensing.md)).

## Building

- **Linux:** `sdk/build-linux.sh [--out DIR] [linux-x86_64] [linux-arm64]`, with Docker. Each is built in the
  manylinux_2_28 image for its architecture (glibc 2.28, a current GCC and CMake), named by its digest; the other
  architecture runs under emulation (buildx). **For a release** the archives uploaded are built at a desk (both
  Linux ones; the arm64 one natively on an ARM desk) and on a Mac (macOS), on the owner's word. **The fleet's Actions
  runner builds linux-x86_64 natively, to check the desk's archive by its sum:** a run of oocs's gate workflow,
  whose job has the build host's Docker (`tools/builder/README.md`):

      forge.py gate start oocs --ref BRANCH --sha SHA \
          --cmd 'sh sdk/build-linux.sh --out /tmp/sdk linux-x86_64'

  The run's log ends with the archive's sha256. **The build is not reproducible yet** (oocs issue 75): from one
  build to the next the archive's file times, the libraries (`ar65` keeps each member's time) and a `.pyc` (its
  source's time) differ, and the programs built on a build host differ from a desk's, so until that is fixed the
  two sums do not match and the check is of the build, not of the bytes. In the job the siblings come
  from the forge (below), with no login. A run keeps no files, so the archive uploaded is the desk's.
  The build hosts have no arm64 emulation, and get none (the owner, 2026-12-30): linux-arm64 is never a runner run.
- **macOS:** `sdk/build-macos.sh [--out DIR] [--without-emulator]`, on a Mac with the Command Line Tools and CMake.
  Each tool is built for arm64 and x86_64 and joined by `lipo`, for macOS 11 and later.

Both stage the sources (`stage.sh`) from the repositories beside this checkout (`REPOS`, or `OOCC_REPO` and the
rest; a missing one is cloned into the cache from `SIBLING_URL`, else in a runner's job from the job's own forge,
else from GitHub), then run `make-sdk.sh` on the platform. The archives go to `build/sdk`
unless `--out` says otherwise. `make-sdk.sh` ends by building two C programs (one linked with OOGS), making a font
and putting them on a card with the SDK it made; with the emulator, it also boots a card with `oo2-test`, once with
`--ooap` (`AP_INFO` reports the OO-AP) and once without it (no card): `oo2_test_ooap_on`.

## A new version

Move the pins (each to a commit on its repository's `main`, merged first), raise `SDK_VERSION`, build every
platform, and check each archive on a clean machine by the guide: the starter's and gs-hello's `make test`. Publishing goes by
[docs/releases.md](../docs/releases.md)'s rules: to the assets site with a `.sha256` beside each archive, fetched
back and checked, on the owner's word.
