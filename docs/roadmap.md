# Roadmap (2026-12-11)

Where we are: OODOS 2.x is at **2.7** (released 2026-12-11) with Basic 1.0 and EDIT on the card, the Mac app at
**1.3.1**, the OO-2 SDK published, and oocc at 1.0. The plan this replaces is in
[history/](history/roadmap-2026-12-09.md).

Every release follows [releases.md](releases.md): the owner accepts it from a beta card before it is prepared, and
anything new a user sees goes to the owner at its first usable milestone.

## Done since 2.4

- **The OO-2 SDK:** one download per platform, a guide and a starter program; C with oocc, no cc65 or new Python.
- **On the OO-2 itself:** D-Flat as a library, EDIT 1.0 (from FreeDOS Edit, GPL) and Basic 1.0 (OOBASIC's IDE),
  each with undo and redo, Find and Replace that wrap, and an idle CPU when waiting.
- **OODOS 2.5 to 2.7:** EDIT and Basic on the card, `-` switches everywhere (the `/` forms removed in 2.7), the
  timed input wait, F5 in Basic from 26 s to about 2 s, fully buffered C files.
- **The Mac app 1.2 to 1.3.1:** the OO-2 by default, the mouse, Command keys as Control keys, Caps Lock in step.
- **Process:** acceptance first, beta versions on `main`, licences stated once, the names and logos as trademarks.

## OODOS 2.8 (next)

The headline is **Basic 2.0** and **comparing files**. Each item ends its milestones with a beta card the owner tries.

1. **Basic 2.0** ((oobasic `docs/basic-ide-2.8.md`)): several programs open at once (F5 runs the active one), options
   saved, EDIT's useful menu items, a run in the program's own folder, "Basic 2.0" on the card.
2. **Arranging windows and Compare** in D-Flat, for EDIT and Basic (oodos `hw/future/dflat-compare.md`): Tile and
   Cascade; Compare side by side with differences coloured and copied across; Basic's compare after Basic 2.0's
   first milestone.
3. **The shell** (oodos `hw/future/shell-programs.md`, decided): CLS, the arrow keys, line editing and a history
   of 10 on the screen, and in the Mac app Command and Option with the arrows; most commands moved out into programs, with TREE, MOVE, HELP from files, ZIP and UNZIP.
4. **Fixes:** keys lost just after an INPUT prompt, D-Flat's repaint speed, Basic's window title, the flaky
   pointer test.

## oocc

1. **1.5:** frames over 255 bytes, struct returns and C99 in the front end, the `__far` qualifier, the `--model`
   option (`--data-model` deprecated first), C5 steps 1 and 2 (a faster OODOS library; ca65 and ld65 running on the
   OO-2). SMALL only if a measurement says it pays (oocc `plans/models-1.5.md`, under review).
2. **1.6:** cc65 compiling itself on the OO-2. Its measured speed decides the C and assembly IDE.
3. **An Objective-C spike:** a runtime of our own and a measured message send, with objc1 as a prototype only;
   then an Objective-C front end of oocc's own (oocc `plans/roadmap.md`).
4. **2.0:** Objective-C programs on OODOS.

## Developing on the OO-2

[plans/on-oo2-development.md](plans/on-oo2-development.md): D-Flat, EDIT and Basic are done; next the C and
assembly IDE in oocc, once cc65 runs on the machine (oocc 1.6).

## The OO-AP and OOBASIC's arithmetic

The path to **GW6**, OOBASIC's single-precision arithmetic on the OO-AP card: APO2 (the card on the OO-2, kit
0.13), APE6 (the card in the emulator, off by default), APD2's scalar half, then GW6; `ooap`'s AP5-AP7 beside it;
GW8 after GW6. Waits behind 2.8.

## OODOS 2.9: the font manager, tidier output, and interactive help

Fonts kept in `SYSTEM:/System/Fonts` as **PSF2**, made from **BDF** sources by a host tool (which also takes PCF and
OTB); loaded on demand into the video card's memory (an 8x16 font is 4 KB: a 512 KB budget holds 128) and shared by
handle, so a program never copies a font; calls to open, close, list and install; a Font choice in D-Flat's Display.
A curated set of free fonts, chosen by the owner in BDF, each licence listed. Design note first (2.8), built in 2.9.

**Tidier output from the system's commands**, VER, INFO and STATUS first: laid out to fit the 80-column screen and
easy to read (VER's interfaces line runs past column 80 today). The owner is drawing an example of each; the commands
are built to match them, in the shell or in the programs that 2.8 moves them into.

**Interactive help.** HELP as a full-screen browser: an index of every book (the system's, EDIT's, Basic's), easy
navigation between pages, and `HELP word` opening its page there; 2.8's text HELP stays for redirected output and
COM1. **Mockups of its screens come first**, for the owner to choose from, before anything is built
(`oodos` `hw/future/help-system.md`, milestones 2 and 3).

**Wrapping in EDIT, soft and hard.** Today's "Word wrap" only breaks lines as you type (hard wrap, line breaks put
in the file); a file with long lines, NOTICE.TXT say, still reads one line a row. 2.9 gives both: **soft wrap**, long
lines shown folded at the window's edge without changing the file, and **hard wrap**, today's, named so it is clear.
In D-Flat's edit box, so the cursor, scrolling, blocks and Compare work with it; Basic keeps it off. Design and
mockups first, for the owner to choose from.

## To design, not yet scheduled
- **OODOS's deferred list** from the 2.0 freeze: environment variables, Exec, callable modules, pipes.
- OOBASIC's random files writing at each `PUT`; the ten-program memory-pool stress test.
- **OOFS: faster checksums and transaction finish.** A rename spends about 0.16-0.22 s inside OOFS, most of it
  finishing the transaction and computing CRC32C; speeding them up would make every OOFS write faster. Measure first.
- **A faster program start.** Starting and ending any program costs about 0.14 s, which every command that 2.8 moved
  out of the shell pays (DIR, COPY, DELETE, MOVE, MKDIR, HELP). Measure where it goes in the loader first.
- **ZIP faster.** ZIP compresses text at about 6 KB/s (16 s for 100 KB; UNZIP 23 KB/s); its parse loop is still C,
  and the design estimated 15-25 KB/s with it in assembly too. Measure first.

## Housekeeping

- Licence files beside third-party code in oo-1 and oo-2 (KiCad symbols) and ooap (GW-BASIC).
- oocc's test harness on OODOS 2.3 and later cards; two small C-library bugs.
- Old unmerged branches: `ooe-6502` `docs/ooap-plan`, `oo-2` `feat/apo1-ooap-pointer`.

## Long horizon (no dates)

- Real OO-2 boards: the hardware track.
- The OO-AP's later microcode work.

## The recommended order

1. OODOS 2.7 and the Mac app 1.3.1: released 2026-12-11.
2. OODOS 2.8: Basic 2.0 milestone 1 and the shell's milestone 1 first, then Compare A-B, then the rest.
3. oocc 1.5 beside 2.8 (it touches no card until its pin moves).
4. The font manager in 2.9, with the owner's fonts, tidier output from VER, INFO and STATUS, and interactive help
   (mockups first).
5. The OO-AP path to GW6 after 2.8.
