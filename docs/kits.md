# Kits

A **kit** is a frozen, versioned set of the files that describe one machine, with no operating system in it. Each
is a folder in `ooe-6502`: `oo1/1.0`, `oo2/0.12`. It holds:

- **The machine file** (`backplane.machine` for the OO-1, `oo-2.machine` for the OO-2): which cards sit in which
  slots, and their settings.
- **The ROM BIOS**, whole (`bios.rom`) and as the even and odd halves the flash chips hold (`bios-even.rom`,
  `bios-odd.rom`), with its labels for the debugger (`bios.rom.lbl`).
- **Licences**, such as the CC BY-SA licence of the font inside the BIOS.
- **A MANIFEST**: the source commit of `oo-1` or `oo-2` that built it, the file each came from, and a sha256 for every
  file. `ooe-6502`'s `tools/check_kit.py` holds each kit to its MANIFEST, so a kit never changes once made.

The operating system isn't in the kit. The OO-1's OODOS comes on a disk; the OO-2's on an SD card that the emulator
fetches from the assets site and checks. So a newer OODOS can run on a kit without a new kit, as long as it runs on
that kit's BIOS.

## The current kits

| Kit | Machine | BIOS | Used by |
|---|---|---|---|
| `oo1/1.0` | OO-1 | 1.0 | Frozen. The site's OO-1 emulator and the Mac app |
| `oo2/0.12` | OO-2 | 0.12 | The site's OO-2 emulator and the Mac app; OODOS 2.x's released cards run on it. OODOS's automated tests boot `oo2/0.11` unless `OO2_KIT` names another |

Older OO-2 kits (0.1 to 0.11) stay in `ooe-6502`, frozen. The next, 0.13, is planned for the OO-AP card (APO2).

## Making and carrying a kit

1. `oo-2` (or `oo-1`) builds it: `tools/make_kit.py` writes the folder and its MANIFEST from a commit of its `main`.
2. `ooe-6502` takes the folder on a branch, as built, and `tools/check_kit.py` checks it.
3. The users move to it, each on a branch: the web build (`apps/web/CMakeLists.txt`'s `EMU_OO2_KIT`), the Mac app
   (`apps/mac/project.yml`), and OODOS's tests where they name a kit.
4. A new BIOS or card set is a new kit with a new number. A kit already made is never edited.
