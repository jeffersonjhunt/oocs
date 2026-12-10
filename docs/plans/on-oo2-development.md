# Developing on the OO-2 itself (plan, 2026-12-09)

The goal: write, build and run programs inside the OO-2, in BASIC first, then in C and assembly, with text-mode
tools that look and work like the DOS tools of their day. It runs beside the OO-2 SDK work (programs built on a Mac
or Linux machine), and shares its libraries.

## What the OO-2 already gives a text-mode program

- **The console:** 80 by 30 cells, each a character and an attribute (16 foreground and 16 background colours), in
  the IBM VGA 8x16 font, box-drawing characters included. A program can hold the display and draw its own cells
  (programmer's guide, chapter 8).
- **Input:** key events (the USB usage, the modifiers, the character) and mouse events (movement, wheel, buttons)
  (chapter 7).
- **Bundles:** a folder flagged as one (`EDIT.APP`) runs as a program, with its own files beside it, and the card
  maker can put one on the card.
- **OOBASIC** already runs on the machine: a language written and run there.

## The pieces, and where each lives

| Piece | Repository | Licence |
|---|---|---|
| **D-Flat**, a text-mode window library for OO-2 programs | `oodos` | MIT, with credit to Dr. Dobb's Journal |
| **EDIT**, a text editor, shipped as `EDIT.APP` | `oodos` | GPL v2, as FreeDOS EDIT |
| **The BASIC IDE** | `oobasic` | OOBASIC's own notices |
| **oocc on the OO-2**, then **the C and assembly IDE** | `oocc` | oocc's |

**D-Flat** is Al Stevens's library from Dr. Dobb's Journal (1991-1995). The README of its last version, 20
(February 1995), puts it in the public domain, asking only for credit to Dr. Dobb's Journal as its first publisher.
The port starts from that original, not from the copy inside FreeDOS EDIT, which is GPL v2. So the library stays
MIT, and any developer can link to it whatever their own program's licence. It becomes part of the SDK, with its
header and library.

## Phases

1. **D-Flat on the OO-2** (`oodos`). The library as it was, over a thin port layer: the console's cells, the key
   and mouse events turned into the key codes D-Flat expects, the timer, and files. 30 rows instead of 25. A small
   demo program; tests run headless in the emulator (keys in, the screen's cells checked).
2. **EDIT** (`oodos`). FreeDOS EDIT's editor on our D-Flat, in place of its own copy. Its code stays GPL v2, in its
   own folder with the licence beside it; the D-Flat library it links to stays MIT. It ships as `EDIT.APP` on the
   OODOS card, the first application shipped as a bundle, with its help file inside.
3. **The BASIC IDE** (`oobasic`), for OOBASIC as it is (line numbers), on D-Flat, in the same way as EDIT: edit a program, run it in OOBASIC, and on an
   error land on the line that failed. OOBASIC may need a small hook for that (run a program from the IDE, then hand
   back the error and its line).
4. **Can oocc run on the OO-2?** (`oocc`, in parallel with 1-3). Build the compiler, assembler and linker as OODOS
   programs and measure them: size, memory, speed at 10 MHz. Find what OODOS would have to add (larger programs, one
   program running another and waiting for it, file sizes). The result is a go or no-go, brought to the owner.
5. **The C and assembly IDE** (`oocc`), if 4 says go: in the manner of Turbo C, on D-Flat. Edit, compile, a list of
   errors to step through, run, and assembly as well as C.

Each phase is its own branch and milestone, merged on the owner's word. Programs built here use oocc's C, as the SDK
does; assembly only where speed needs it.

## Decided

- **EDIT is ported, under GPL v2** (the owner, 2026-12-09): FreeDOS EDIT's code keeps its licence, in its own folder
  in `oodos`, shipped on the card with its source public. It is the only GPL code in `oodos`.
- **The BASIC IDE is for OOBASIC as it is,** with line numbers (the owner, 2026-12-09).
