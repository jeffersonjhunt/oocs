# Roadmap (2026-12-13)

Where we are: OODOS 2.x is at **2.8** (released 2026-12-13) with Basic 2.0 and EDIT on the card, the Mac app at
**1.4**, the OO-2 SDK published, and oocc at 1.0. `main` is OODOS 2.9 beta. The plan this replaces is in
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
- **OODOS 2.8** (2026-12-13): Basic 2.0 (several programs, options kept, the shell from the File menu, Compare); Tile,
  Cascade and Compare in EDIT; the shell's line editing, a history of 10, CLS; most commands moved into programs, with
  TREE, MOVE, HELP as text with a pager, ZIP and UNZIP; the OO Term console font; the `.HLP` format frozen.
- **The Mac app 1.4** (2026-12-13): Command and Option with the arrows, Option-Shift-arrows for Compare, the pointer
  on entry, 2.8's card built in. The website's OO-2 runs 2.8 and takes the Mac's arrow keys too.

## OODOS 2.9 (next): the font manager, tidier output, interactive help, and wrapping

Each item ends its milestones with a beta card the owner tries; the new screens start with mockups the owner
chooses from.

**The font manager.** Fonts kept in `SYSTEM:/System/Fonts` as **PSF2**, made from **BDF** sources by a host tool (which also takes PCF and
OTB); loaded on demand into the video card's memory (an 8x16 font is 4 KB: a 512 KB budget holds 128) and shared by
handle, so a program never copies a font; calls to open, close, list and install; a Font choice in D-Flat's Display.
A curated set of free fonts, chosen by the owner in BDF, each licence listed. Decided (oodos
`hw/future/font-manager.md`), four milestones.

**Tidier output from the system's commands**, VER, INFO and STATUS first: laid out to fit the 80-column screen and
easy to read (VER's interfaces line runs past column 80 today), as the owner drew them; `VER` names the shell
**OOShell** and the interface groups in two columns, `STATUS -v` shows more. Decided (oodos
`hw/future/command-output.md`): one milestone and one card, then the other commands one at a time.

**Interactive help.** HELP as a full-screen browser: an index of every book (the system's, EDIT's, Basic's), easy
navigation between pages, and `HELP word` opening its page there; 2.8's text HELP stays for redirected output and
COM1. **Mockups of its screens come first**, for the owner to choose from, before anything is built
(`oodos` `hw/future/help-system.md`, milestones 2 and 3). In EDIT's and Basic's help box: pages faster, links to
other books ignored safely, "All help..." in the Help menu, and Basic's `{}` links made by mkhelp.py.

**Wrapping in EDIT, soft and hard.** Today's "Word wrap" only breaks lines as you type (hard wrap, line breaks put
in the file); a file with long lines, NOTICE.TXT say, still reads one line a row. 2.9 gives both: **soft wrap**, long
lines shown folded at the window's edge without changing the file, and **hard wrap**, today's, named so it is clear.
In D-Flat's edit box, so the cursor, scrolling, blocks and Compare work with it; Basic keeps it off. Design and
mockups first, for the owner to choose from.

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
GW8 after GW6. Free to start now that 2.8 is out.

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
- A stale "EDIT (2.7)" comment in ooe-6502's web keys test.

## Long horizon (no dates)

- Real OO-2 boards: the hardware track.
- The OO-AP's later microcode work.

## The recommended order

1. OODOS 2.8 and the Mac app 1.4: released 2026-12-13.
2. OODOS 2.9: the mockups for interactive help and for wrapping first, for the owner to choose from; tidier output
   and the font manager's first milestone beside them (both decided); then the rest, each with a beta card.
3. oocc 1.5 beside 2.9 (it touches no card until its pin moves), once the owner has answered its questions.
4. The OO-AP path to GW6, now that 2.8 is out.
