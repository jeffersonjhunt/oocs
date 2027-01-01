# Kits

A **kit** is a frozen, versioned set of the files that describe one machine, with no operating system in it. Each
is a folder in `ooe-6502`: `oo1/1.0` for the OO-1, and one under `oo2/` for each OO-2 kit. It holds:

- **The machine file** (`backplane.machine` for the OO-1, `oo-2.machine` for the OO-2): which cards sit in which
  slots, and their settings.
- **The ROM BIOS**, whole (`bios.rom`) and as the even and odd halves the flash chips hold (`bios-even.rom`,
  `bios-odd.rom`), with its labels for the debugger (`bios.rom.lbl`).
- **Licences**, such as the CC BY-SA licence of the font inside the BIOS.
- **In the OO-1's kit only,** from OODOS 1.0: `diskdefs` (the cards' CP/M formats), `ooldr.lbl` (the loader's
  labels) and GW-BASIC's licence.
- **A MANIFEST**: the source commit of `oo-1` or `oo-2` that built it, the file each came from, and a sha256 for every
  file. `ooe-6502`'s `tools/check_kit.py` holds each kit to its MANIFEST, so a kit never changes once made.

The operating system isn't in the kit. The OO-1's OODOS comes on a disk; the OO-2's on an SD card that the emulator
fetches from the assets site and checks. So a newer OODOS can run on a kit without a new kit, as long as it runs on
that kit's BIOS.

## The kits

- **The OO-1 has one:** `oo1/1.0`, with BIOS 1.0, frozen. The site's OO-1 emulator and the Mac app use it.
- **The OO-2 has many:** every one made stays in `ooe-6502`'s `oo2/`, frozen, and the newest is the folder with
  the highest number. No kit is named here as current, because the page went stale each time one was made. Read
  which kit each user is on where it is set:

| User | Where its kit is named |
|---|---|
| The OO-2 SDK | `KIT` in [sdk/pins](../sdk/pins) |
| The site's OO-2 emulator | `EMU_OO2_KIT` in `ooe-6502`'s `apps/web/CMakeLists.txt` |
| The Mac app | `ooe-6502`'s `apps/mac/project.yml` |
| OODOS's automated tests | `oodos`'s `test/oo2/CMakeLists.txt`, unless `OO2_KIT` names another |

## Making and carrying a kit

1. `oo-2` builds it: its `tools/make_kit.py` writes the folder and its MANIFEST from a commit of its `main`. (`oo-1` has
   no such tool: its one kit, `oo1/1.0`, is frozen, and its MANIFEST names the `oo-1` tags its files came from.)
2. `ooe-6502` takes the folder on a branch, as built, and `tools/check_kit.py` checks it.
3. The users move to it, each on a branch: the web build (`apps/web/CMakeLists.txt`'s `EMU_OO2_KIT`), the Mac app
   (`apps/mac/project.yml`), and OODOS's tests where they name a kit.
4. A new BIOS or card set is a new kit with a new number. A kit already made is never edited.
