The OO-2 SDK
============

Everything needed to write programs in C (and 65816 assembly) for the OO-2 and its operating system, OODOS 2.x,
build them, put them on a card and run them in the emulator. VERSION.txt says which version of each part this is.

The guide is docs/oo2-development.md in the oocs repository:
https://github.com/jeffersonjhunt/oocs/blob/main/docs/oo2-development.md

What is here
------------

  bin/cl65, cc65, ca65, ld65, ar65, od65
                    oocc, the One Off C Compiler: compiler, assembler, linker, librarian, object dumper.
                    `cl65 -t oodos -O -o PROG.816 prog.c os.lib` builds an OODOS program.
  include/          the C headers: the C library's, <oodos.h> (oocc's), <os.h> (OODOS's own calls) and <gs.h>
                    with gs/ (OOGS, One Off Graphics & Sound: the library for games)
  asminc/           the assembler's includes, with os.inc (OODOS's calls, for ca65)
  lib/              the libraries: oodos.lib (the C library and start-up for OODOS programs), os.lib (os.h's
                    calls), oogs.lib (gs.h's calls), oogs-muldiv.lib (the same, for cl65 -muldiv), and oocc's
                    others, muldiv.lib among them
  cfg/              the link configs: oodos.cfg (cl65 -t oodos), oodos-bank.cfg (--bank-align)
  bin/mkfs.oofs, oofs, fsck.oofs
                    OOFS's tools: make a volume, copy files on and off it, check it
  bin/ooe-emulator  the command-line emulator (ooe-6502's), which runs the OO-2 from its kit
  bin/oo2-run       boot a card in the emulator: `oo2-run CARD.img`
  bin/oo2-mkcard    make a card with your programs on it: `oo2-mkcard --command PROG=PROG.816 card.img`
  bin/oo2-test      run a card headless, by a script of keys to type and text to wait for: `oo2-test CARD.img SCRIPT`
  bin/oo2-font      make an OO-2 font (PSF2) from a BDF, PCF, OTB or PSF font, for OODOS 2.9's FONT -I to install:
                    `oo2-font myfont.bdf MYFONT.PSF`
  share/oo2/kit/    the OO-2's machine file and ROM (the kit the emulator runs)
  share/oo2/card/   the released OODOS card, and its sha256
  share/oo2/tools/  oodos's card maker (mkcard.py) and font tool (oo2font.py), which oo2-mkcard and oo2-font use
  LICENSES/         each part's licence and notices

Using it
--------

Unpack it anywhere. The tools find their headers, libraries and configs beside their own bin/ folder, so nothing
needs installing or setting: put bin/ on PATH, or name the folder in your Makefile (OO2SDK=...; $(OO2SDK)/bin/cl65).

oo2-mkcard, oo2-test and oo2-font are Python 3 scripts: the python3 your system has (3.9 or later) is enough. Nothing else is
needed but make and a shell.

    export OO2SDK=$PWD/oo2-sdk-<version>-<platform>
    $OO2SDK/bin/cl65 -t oodos -O -o HELLO.816 hello.c os.lib
    $OO2SDK/bin/oo2-mkcard --command HELLO=HELLO.816 hello.img
    $OO2SDK/bin/oo2-run hello.img          (HELLO at the SYSTEM:/> prompt; Ctrl-] then q to quit)

Include OODOS's header as <os.h>, with angle brackets: cc65 looks for "os.h" only beside your sources and in -I
folders. A program that uses OOGS includes <gs.h> and names oogs.lib after its sources:

    $OO2SDK/bin/cl65 -t oodos -O -o GAME.816 game.c oogs.lib

Built with -muldiv (the NorthBridge's multiply and divide unit, chipset revision 7: the kit oo2/0.17), it names
oogs-muldiv.lib in its place:

    $OO2SDK/bin/cl65 -t oodos -O -muldiv -o GAME.816 game.c oogs-muldiv.lib

Licences
--------

Each part keeps its own licence: LICENSES/README.txt lists them. The OO-2's ROM and the OODOS card carry the IBM VGA
8x16 font from VileR's Ultimate Oldschool PC Font Pack, under CC BY-SA 4.0. The card's other fonts each keep their
own licence, beside them on the card and in LICENSES/card/fonts/. The card carries OOBASIC, derived from
Microsoft's GW-BASIC (MIT). A font oo2-font converts isn't the SDK's: it keeps its own licence, which goes on the
card beside it.
