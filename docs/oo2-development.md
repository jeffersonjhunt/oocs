# Writing programs for the OO-2

This guide takes you from an empty Linux or Mac machine to a C program running on the OO-2 under OODOS 2.x: built,
put on a card, run in the emulator and tested automatically. You write in C. Assembly is there when you want it or
need the speed.

Everything comes in one download, the **OO-2 SDK**: the C compiler, OODOS's headers and libraries, the file system's
tools, the emulator with the machine's kit, the released OODOS card, OOGS (the library for games), and four small
tools that tie them together.
You don't install a compiler, and you don't build anything from source.

## 1. What you need

- **Linux** on x86-64 or arm64, with glibc 2.28 or later (Debian 10, Ubuntu 20.04, RHEL 8, Fedora 29 and anything
  newer);
  or **macOS** 11 or later, on Apple silicon or Intel.
- **make**, a **shell**, **tar** and **curl**.
- **python3**, the one your system already has (3.9 or later). Three of the SDK's tools are Python scripts that use
  only its standard library. Nothing is installed with pip.

On Debian or Ubuntu:

```
sudo apt install make python3 curl ca-certificates
```

On a Mac, the Command Line Tools give make and python3 (3.9):

```
xcode-select --install
```

That's all. You don't need cc65, a C compiler for your own machine, CMake or Docker.

## 2. Get the SDK

There is one archive for each platform: `linux-x86_64`, `linux-arm64` and `macos-universal`. Each has a `.sha256`
beside it. Download both, check the sum, and unpack the archive wherever you like:

```
V=0.13.0
P=linux-x86_64                       # or linux-arm64, or macos-universal
U=https://assets.oneoffendeavors.com/oo-2/sdk/$V
curl -fLO $U/oo2-sdk-$V-$P.tar.gz
curl -fLO $U/oo2-sdk-$V-$P.tar.gz.sha256
sha256sum -c oo2-sdk-$V-$P.tar.gz.sha256          # on a Mac: shasum -a 256 -c ...
tar -xzf oo2-sdk-$V-$P.tar.gz
export OO2SDK=$PWD/oo2-sdk-$V-$P
```

Put the `export` line in your shell's profile, or give `OO2SDK=...` to make each time. Download with curl, as
above. A Mac marks a file a browser downloads, and then won't run the SDK's tools; if that happens, clear the mark
with `xattr -dr com.apple.quarantine $OO2SDK`.

**What's new in 0.13.0.** Its card is OODOS 2.18, its compiler oocc 1.17 and its kit `oo2/0.17`, the OO-2 whose north
bridge (revision 7) has a multiply and divide unit. What you will notice:

- **`-muldiv`:** cl65's and cc65's new flag, off by default, does each multiply, divide and modulo on the north
  bridge's unit, with the same results as without it. `cl65 -muldiv` links oocc's `muldiv.lib` itself. A program
  built with it needs revision 7: on an older chipset it says so and ends before `main()`. The SDK's kit is
  `oo2/0.17`, so `oo2-run` and `oo2-test` run such a program; one built without `-muldiv` runs as before, on either
  kit.
- **OOGS has two libraries:** `oogs.lib`, as before, and `oogs-muldiv.lib`, OOGS built with `-muldiv`, for a program
  built with it (section 6). Name one of the two, never both.
- **OODOS 2.18:** the OO-AP's jobs and direct mode for programs (group `$15`'s interface 2), a sound load that returns
  at once and gives its end as an event (`snd_fstart`, the sound group's interface 4), and a system card with
  `Applications` and `Documents` folders, sample music for `PLAY`, and oocc 1.17's compiler, assembler and linker, so
  a C program can be built on the OO-2 itself. Its
  [CHANGELOG](https://github.com/jeffersonjhunt/oodos/blob/main/CHANGELOG.md) has the whole list.
- **oocc 1.17:** `-muldiv`, and `<ooap.h>`'s calls for the OO-AP's vector memory, overlays, jobs and direct mode.
  `__OOCC__` is `0x011100`. Its [CHANGELOG](https://github.com/jeffersonjhunt/oocc/blob/main/CHANGELOG.md) has the
  whole list.
- **OOGS:** the OO-AP's jobs (`gs/gsa.h`: `gsa_open`, `gsa_load`, `gsa_pack` and batches), and 16.16 fixed-point
  multiply and divide (`gs/gsf.h`: `gsf_mul`, `gsf_div`), on the unit in `oogs-muldiv.lib`. Its
  [CHANGELOG](https://github.com/jeffersonjhunt/oogs/blob/main/CHANGELOG.md) has the whole list.

**What was new in 0.12.0.** Its compiler is oocc 1.16, with OO-AP 0.7's headers, and its emulator fits the OO-AP 0.7
card; its card is still OODOS 2.17 and its kit `oo2/0.16`. What you will notice:

- **The OO-AP at 0.7:** oocc's `include/ooap/` is OO-AP 0.7's (a 44-byte job, each operand with its own element width,
  and new vector operations), and `oo2-test --ooap` and `oo2-run --ooap` fit the 0.7 card it describes. `<ooap.h>`'s
  calls are unchanged, so a program that uses them builds as before.
- **`__OOCC__` is a `long`:** from oocc 1.16 it has a byte for each part of the version (`0x011000`), and so has
  ca65's `.VERSION`. `#if` and `.if` comparisons mean what they did; a program that keeps it in an `int`, prints it
  with `%x` or places it with `.word` must use a `long`, `%lx` or `.dword`.
- **oocc 1.16:** `NSString`, `NSMutableString` and `@"..."` literals (Objective-C is still a preview), lock points that
  cost no call until a program's first thread, and CC65.816's read-only data in a bank of its own. Its
  [CHANGELOG](https://github.com/jeffersonjhunt/oocc/blob/main/CHANGELOG.md) has the whole list.
- **OOGS's jobs:** `gs/gsj.h` splits a frame's work into parts that run on both CPUs, and `gsr_cols_at` draws columns
  from a job. Its [CHANGELOG](https://github.com/jeffersonjhunt/oogs/blob/main/CHANGELOG.md) has the whole list.

**What was new in 0.11.0.** Its card is OODOS 2.17; its compiler is still oocc 1.15, its kit `oo2/0.16` and its OOGS as
in 0.10.0. What you will notice:

- **Threads work:** OODOS 2.17 has the thread calls, so a program using oocc's `<threads.h>` runs on this SDK's card.
  A program runs up to eight threads, the main one counted, which share its memory, files and console and run on
  either CPU, with locks and waits between them. OODOS's own calls are `th_start`, `th_join` and the rest
  (`TH_START` to `TH_WAKE`, group $04's interface 5). The program still ends as a whole: `exit` from any thread, a
  fault in any thread, or Break ends every thread.
- **OODOS 2.17's `PLAY`** plays SID, WAV, MP3 and MOD files from the shell. Its
  [CHANGELOG](https://github.com/jeffersonjhunt/oodos/blob/main/CHANGELOG.md) has the whole list.

**What was new in 0.10.0.** Its compiler is oocc 1.15, its card OODOS 2.16 and its kit `oo2/0.16`. What you will
notice:

- **oocc 1.15:** C11's threads in the C library (`<threads.h>`, `timespec_get`), and a library that threads may
  share: the heap, the streams, `atexit`'s tables and the OO-AP are locked once a second thread has existed, and each
  thread has its own `errno`. Its fixes: a compound literal in a function has automatic storage, a later union
  member's initializer replaces the whole union, a designator may name an anonymous member's, `printf`'s `%#o`, the
  format check's `hh` and `%n`, and CC65.816 at `-O` in time on large functions. **Objective-C** from source (`.m`
  files, classes, categories, protocols and message expressions) is a **preview until oocc 2.0**: what it compiles
  and the records it writes may still change. A program with no threads is a little larger (72 to 96 bytes) and a
  little slower, by each stream's lock. Its [CHANGELOG](https://github.com/jeffersonjhunt/oocc/blob/main/CHANGELOG.md)
  has the whole list, and what a program that relied on the old behaviour notices.
- **`<threads.h>` builds;** OODOS's thread calls came with OODOS 2.17, so a program that uses threads needs SDK 0.11.0
  or later and its 2.17 card.
- **OODOS 2.16:** two CPUs (the dual-816 CPU card: programs run on both, and new and woken ones go to the less loaded
  one), `BENCH`, a benchmark of the whole machine, `PATH` alone saying where programs are found, `SET` and the
  Environment file, paths up to 511 characters, and cards of 128 MB. Its
  [CHANGELOG](https://github.com/jeffersonjhunt/oodos/blob/main/CHANGELOG.md) has the whole list.
- **OOGS's texture columns are faster:** `gsr_cols` reads a post's texture once, so a full 320-wide view at mid
  distance costs about 1,483 cycles a column, where it cost about 1,521 (46.4 ms a frame, where it was 47.6).
- **The kit `oo2/0.16`** is the OO-2 with the dual-816 CPU card, whose second CPU is optional; the emulator runs two
  busy CPUs faster than before.

**What was new in 0.9.0.** Its compiler is still oocc 1.14, its card OODOS 2.14.1 and its kit `oo2/0.15`; its OOGS
has its code in a bank of its own. What you will notice:

- **OOGS's code is in `LIBCODE2`**, the second library bank, not in `LIBCODE` beside the C library's: the C library
  and OOGS each have a bank of up to 64 KB, and neither crowds the other. No call changed, as every call between
  them was long already. A `.816` has at most 16 segments, so a program linking OOGS gets `CODE` to `CODE13` for its
  own code, one fewer than one that doesn't (section 6).

**What was new in 0.8.0.** Its compiler is oocc 1.14 and its card OODOS 2.14.1 (a sixel picture on the main screen
after a full-screen program shows again); its kit is still `oo2/0.15` and its OOGS as in 0.7.0. What you will notice,
each from oocc 1.14:

- **C99's designated initializers and compound literals:** `{ .y = 2, .x = 1 }`, `{ [2] = 5 }` and
  `f(&(struct p){ 1, 2 })`, which were refused before.
- **`long long`, 64 bits, in the library:** `printf`'s and `scanf`'s `ll` and `j`, `strtoll`, `strtoull`, `atoll`,
  `llabs`, `lldiv` and the new `imaxdiv`; `intmax_t` is now 64 bits, so an object built against 1.13 that uses it
  must be rebuilt. A program that uses none of it links nothing new.
- **`-W +port32` warns of `long long`:** 16- or 32-bit arithmetic whose result becomes a `long long`, and a
  `long long` stored into a narrower integer.
- **`stdout` and `stderr` report short writes:** redirected to a file that takes no more, `write` gives the bytes
  OODOS took, `printf` goes negative and `ferror` is set.
- **`ldiv`**, beside `div` and `lldiv`, all three truncating toward zero.
- **stdio's error paths are sound:** no write past a stream's buffer after a failed flush, no bytes written twice by a
  cut-short `fwrite`, and `fclose` closes the stream whatever its flush did.
- **`abort()` and signals on OODOS:** `raise()`'s messages end their line, and oocc's doc/oodos.md says what
  `abort()` and a signal handler do.
- **Objective-C's missed send is faster again**, about 12% fewer cycles than in 1.13.

Printing costs a little more, for stdio's new error checks: on oocc's benchmarks a program is about 0.4 KB (MEDIUM)
to 0.6 KB (LARGE) larger, and one that prints 1% to 2.5% slower. Its
[CHANGELOG](https://github.com/jeffersonjhunt/oocc/blob/main/CHANGELOG.md) has the whole list, and what a program that
relied on the old behaviour notices.

**What was new in 0.7.0.** Its card is still OODOS 2.14, its kit `oo2/0.15` and its compiler oocc 1.13; its OOGS draws
scaled columns and runs in software (`gsr_`, `<gs/gsr.h>`, brought by `<gs.h>`; section 6). What you will notice:

- **Scaled columns** (G5a): `gsr_cols` draws a frame's list of posts, each a texture column scaled to a height, in
  one call, for ray-cast and 2.5D games' walls.
- **Runs** (G5b): `gsr_runs` draws parts of posts, each placed at its own row and clipped to a band of rows, for
  sprites, overlays and anything see-through; a tall run is split at the scaler's rows.

OOGS's [docs/rendering.md](https://github.com/jeffersonjhunt/oogs/blob/main/docs/rendering.md) has each call, the pixel rule and the times measured.

**What was new in 0.6.0.** Its card is still OODOS 2.14, its kit `oo2/0.15` and its OOGS as in 0.5.0; its compiler is
oocc 1.13. What you will notice, each from oocc 1.13:

- **POSIX's file calls:** `open`, `read`, `write`, `lseek`, `close`, `unlink`, `mkdir` and `rmdir` (`<fcntl.h>`,
  `<unistd.h>`), on stdio's descriptors, with `fileno()`, so a ported program needs no file layer of its own.
- **`read()` and `write()` return an `ssize_t`**, 32 bits: a count past 32,767 comes back as itself, not negative.
- **A large `fread()` or `fwrite()` moves by DMA**, about 11 times faster for 64 KB (section 11, "Moving data").
- **`"+"` streams and append streams:** a `"+"` stream's first operation may be a read or a write, and `ftell` on
  an append stream counts from the file's end. `fwrite` with a size or count of 0 gives 0.
- **C99's `_Bool`**, and `<stdbool.h>`'s `bool` is it: a value stored in one is made 0 or 1.
- **`-W +port32` warns** when a wider value is stored into a one-byte enum; `--int-enums` (or `#pragma int-enums`)
  makes enums `int`s, two bytes, as 16-bit DOS compilers do.
- **CC65.816 compiles a function of many branches at `-O` in time.**
- **Objective-C's runtime** (the 2.0 preview, not yet frozen) records protocols, sends `+load` before `main()` and
  gives its object API.

Its [CHANGELOG](https://github.com/jeffersonjhunt/oocc/blob/main/CHANGELOG.md) has the whole list, and what a
program that relied on the old behaviour notices.

**What was new in 0.5.0.** Its card is still OODOS 2.14 and its kit `oo2/0.15`; its compiler is oocc 1.12, and its
OOGS has transfers and sound. What you will notice:

- **OOGS's DMA transfers** (G3): `gst_upload` and `gst_download` move a rectangle between your memory and a surface by
  DMA (where it pays; `gst_path` chooses), and `gst_fload` and `gst_fload_path` load a surface straight from a file
  on the card to the video card, so a picture never needs room in your program. [examples/gs-hello](../examples/gs-hello) now loads its picture that
  way. OOGS's [docs/transfers.md](https://github.com/jeffersonjhunt/oogs/blob/main/docs/transfers.md) says which to use when.
- **OOGS's sound** (G4): `gsn_open` takes the sound card; effects (`gsn_sample_load`, `gsn_play`), music (MOD files,
  .sid tunes and note blocks: `gsn_music_load`, `gsn_music_play`) and streams for speech and long music
  (`gsn_stream_open`, `gsn_stream_feed`), each loaded by DMA, from memory or straight from a file (`gsn_*_fload`,
  `gsn_stream_ffeed`). OOGS's [docs/sound.md](https://github.com/jeffersonjhunt/oogs/blob/main/docs/sound.md) has each call. The SDK's examples make no sound: OOGS's
  own tests check it.
- **oocc 1.12:** `-O2` (counted loops unrolled by two), `-O1` and `-Os`, and `#pragma optimize`'s levels; `argv[0]`
  as the program's full path, `getenv`, `setenv` and `unsetenv`, and `spawnvp` looking in `PATH`, under OODOS 2.14.
  Its [CHANGELOG](https://github.com/jeffersonjhunt/oocc/blob/main/CHANGELOG.md) has the whole list.

**What was new in 0.4.0.** Its card is OODOS 2.14, its compiler oocc 1.11, its kit `oo2/0.15`, and it carries
OOGS. What you will notice:

- **OOGS, One Off Graphics & Sound**, the OO-2's library for games: `#include <gs.h>` and `oogs.lib` (section 6).
  This first version has the display and its frame buffers, surfaces, transfers, input and timing, draw lists,
  sprites, tiles, fonts and text. [examples/gs-hello](../examples/gs-hello) is the smallest program that uses it.
- **`oo2-test`'s `wait-screen TEXT`** runs the machine until the screen shows `TEXT`, counting the machine's time, not
  your computer's (section 9). The starter's test waits on the screen with it, where it slept before.
- **`usb TEXT` types exactly as written**, whatever Caps Lock is: a `key capslock` before it is no longer needed.
- **OODOS 2.14:** a program's own path and an environment (`PROC_PATH`, `PROC_ENVGET` and the rest), rectangles to
  and from the screen by DMA (`VID_WRITE`, `VID_READ`), surfaces in one 64 KB bank (`VSF_BANK`), sixel pictures on
  the terminals and `VIEW` to show them, and the OO-AP math card for programs. Its
  [CHANGELOG](https://github.com/jeffersonjhunt/oodos/blob/main/CHANGELOG.md) has the whole list.
- **oocc 1.11:** `<sixel.h>` writes sixel images and `<ooap.h>` reaches the OO-AP, both in `oodos.lib`;
  `--opt-off` names optimizer steps to turn off; a volatile object read through a narrowing cast is read whole.
  A link config of your own that links the Objective-C preview's runtime needs new lines (oocc's CHANGELOG).
- **The kit `oo2/0.15`** has the video card's firmware 1.1, with bitmap 256's 320-pixel WIDE mode and surfaces at a
  bank's start, which OOGS and OODOS 2.14 use, and the USB card's firmware 1.2.

**What was new in 0.3.0.** Its card is OODOS 2.13, and its compiler oocc 1.10. What you will notice:

- **COM1 is a terminal of its own** (from OODOS 2.13): the screen with the USB keyboard is one terminal and COM1
  another, each with its own shell. What a program prints goes to its own terminal, so a program started on the
  screen no longer prints to COM1, which `oo2-run` and `oo2-test` read. A program that takes the display or the
  input events (`VID_OPEN`, `IN_OPEN`) must be started on the screen (`usb PROG\r` in a test, or the debugger's
  `type PROG\r`); from COM1 those calls give `E_UNSUPP`. To tell a test what it is doing, a program writes an
  `ESC _` string, which the screen never shows and COM1 always gets, as the starter's `say()` does (section 9).
- **The card's console starts in 800 x 600 with the VGA font**, 100 columns by 37 rows (its `/System/Startup` has
  `MODE 1` and `FONT VGA`). A program that writes to the console should ask its size (`CON_SIZE`) rather than
  assume 80 x 30. A program that takes the display still gets 640 x 480 unless it asks for another mode, so
  the starter, and its test's `pixel` checks, are as before. `oo2-test`'s text checks read the screen at its size.
- **The mouse pointer and the text cursor are the video card's**, and a program can give the pointer an arrow of its
  own: [`CON_PTRSHAPE`](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/03-function-reference.md#os-010e)
  (the console group's interface 8), `con_ptrshape()` in C. The screen has four terminals (Ctrl+Alt+F1 to F4); with
  COM1's, they are the console group's interface 9: the console calls act on the caller's terminal.
- **256 sound objects** at once, where there were 32 (`SND_OBJECTS`; the sound group's interface 3).
- **oocc 1.10:** `__attribute__ ((constructor))` on a C function has the start-up code call it before `main()`;
  `-O` puts small static functions inline. A link config of your own needs one more line (section 5). It also
  carries a preview of Objective-C for oocc 2.0, which isn't frozen yet.

A program that printed on the screen for a test to read on COM1 now writes `ESC _` strings for it (section 9).
OODOS's [docs/oodos2-freeze.md](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-freeze.md) lists every
change to what earlier releases froze.

**What was new in 0.2.0.** Its card is OODOS 2.9, the first with fonts beyond the console's: `oo2-font` makes one
and `FONT -I` installs it, both on the SDK's own card (section 7). Its compiler is oocc 1.5: the memory models are
named MEDIUM and LARGE (`--model`, which replaces `--data-model`; `-t oodos` is LARGE, as before), `__far` points
into any bank from a MEDIUM program, structs pass and return by value at any size, and MEDIUM's libraries are
`oocc-medium.lib` and `oo2-medium.lib` (they were `oocc.lib` and `oo2.lib`). An OODOS program built with
`cl65 -t oodos` needs no change. And section 9 says how long to wait after a screen change before `pixel` checks it.

`$OO2SDK/README.txt` lists what is inside, and `$OO2SDK/VERSION.txt` says which commit of each part it was built
from. In short:

| In the SDK | What it is |
|---|---|
| `bin/cl65`, `cc65`, `ca65`, `ld65`, `ar65`, `od65` | oocc, the One Off C Compiler (C89 and much of C99: `long long`, `_Bool`, designated initializers, compound literals), with its assembler and linker |
| `include/gs.h`, `lib/oogs.lib`, `lib/oogs-muldiv.lib` | OOGS, the library for games: display, surfaces, input, draw lists, sprites, tiles, text, DMA transfers (from memory and files), sound, scaled columns and runs |
| `include/`, `asminc/`, `lib/`, `cfg/` | the headers, the libraries and the link configs, found by the tools without any setting |
| `bin/oo2-mkcard` | puts your programs on a copy of the OODOS card |
| `bin/oo2-run` | boots a card in the command-line emulator |
| `bin/oo2-test` | runs a card headless, typing keys and waiting for text, for tests |
| `bin/oo2-font` | makes an OO-2 font, a PSF2 file, from a BDF, PCF, OTB or PSF font |
| `bin/ooe-emulator` | the emulator itself |
| `bin/mkfs.oofs`, `oofs`, `fsck.oofs` | the tools of OOFS, OODOS's file system |
| `share/oo2/kit/`, `share/oo2/card/` | the OO-2's ROM and machine file, and the released OODOS card |

## 3. A first program

```c
#include <stdio.h>

int main(void)
{
    printf("Hello from the OO-2!\n");
    return 0;
}
```

Build it, put it on a card, and boot the card:

```
$OO2SDK/bin/cl65 -t oodos -O -o HELLO.816 hello.c
$OO2SDK/bin/oo2-mkcard --command HELLO=HELLO.816 hello.img
$OO2SDK/bin/oo2-run hello.img
```

The machine boots OODOS, and the shell shows `SYSTEM:/>`. Type `HELLO` and Return. Press Ctrl-] and then `q`
Return to leave the emulator.

`-t oodos` is the whole recipe: oocc's LARGE memory model, OODOS's start-up code and C library, and a `.816` file, the
program format OODOS loads.

## 4. What to read, and why

Everything is on GitHub, on each repository's `main` branch. Read these as you need them; this guide links to the
parts it uses.

| Repository | Read it for |
|---|---|
| [oodos](https://github.com/jeffersonjhunt/oodos) | **The OODOS 2.x Programmer's Guide** ([docs/oodos2-programmers-guide](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/README.md)): every call your program makes. The [User's Guide](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-users-guide/README.md): the shell, volumes and cards. `oodos2/include/os.h` is the header. |
| [oocc](https://github.com/jeffersonjhunt/oocc) | The compiler: [doc/oodos.md](https://github.com/jeffersonjhunt/oocc/blob/main/doc/oodos.md) (C programs for OODOS: stack, heap, files, code size), [doc/getting-started.md](https://github.com/jeffersonjhunt/oocc/blob/main/doc/getting-started.md), each tool's options in [doc/guide](https://github.com/jeffersonjhunt/oocc/blob/main/doc/guide/README.md), and the calling convention for assembly in [spec/abi-65816.md](https://github.com/jeffersonjhunt/oocc/blob/main/spec/abi-65816.md). |
| [oo-2](https://github.com/jeffersonjhunt/oo-2) | The machine: its hardware design, `hw/design.md`, the book behind the video and sound cards. |
| [ooe-6502](https://github.com/jeffersonjhunt/ooe-6502) | The emulator: its README's "Bring-up tools" (the debugger), and the Mac app's README. |
| [oofs](https://github.com/jeffersonjhunt/oofs) | OOFS, the file system on the card, and its tools. |
| [oogs](https://github.com/jeffersonjhunt/oogs) | OOGS, the library for games: [docs/reference.md](https://github.com/jeffersonjhunt/oogs/blob/main/docs/reference.md) (the display, surfaces, input and timing), [docs/drawing.md](https://github.com/jeffersonjhunt/oogs/blob/main/docs/drawing.md) (draw lists, sprites, tiles, fonts and text), [docs/transfers.md](https://github.com/jeffersonjhunt/oogs/blob/main/docs/transfers.md) (DMA, from memory and straight from files: `gst_upload`, `gst_download`, `gst_fload`) and [docs/sound.md](https://github.com/jeffersonjhunt/oogs/blob/main/docs/sound.md) (effects, music and streams: `gsn_`) and [docs/rendering.md](https://github.com/jeffersonjhunt/oogs/blob/main/docs/rendering.md) (scaled columns and runs: `gsr_`). |
| [oocs](https://github.com/jeffersonjhunt/oocs) | How the parts fit: this guide, the starter program in `examples/starter`, and the smallest OOGS program in `examples/gs-hello`. |

## 5. Your program's repository

Start from the starter program, [examples/starter](../examples/starter). Without git, take it from GitHub's
archive of this repository:

```
curl -fL https://github.com/jeffersonjhunt/oocs/archive/refs/heads/main.tar.gz | tar -xz --strip-components=2 oocs-main/examples/starter
cd starter && make test
```

Copy the folder, rename it, and change `NAME` in its Makefile. For a game, start from
[examples/gs-hello](../examples/gs-hello) instead, laid out the same way: it links OOGS. The starter is laid out like
this:

```
starter/
  Makefile           build, card, run, test, clean
  LICENSE
  src/starter.c      the program (more .c and .s files go here)
  test/starter.test  the test: keys to type and text to wait for
  build/             everything made (keep it out of git)
```

The Makefile names the SDK by one variable, `OO2SDK`, and calls its tools by their full path. Nothing else needs
setting: `cl65` finds the compiler, assembler and linker beside itself, and the headers, libraries and link configs
beside its `bin/` folder.

**A link config** is only needed if your program's layout is unusual. `cl65 -t oodos` uses the SDK's
`cfg/oodos.cfg`. To change it, copy that file into your repository and link with `-C yours.cfg` (oocc's
[doc/oodos.md, "Layouts of your own"](https://github.com/jeffersonjhunt/oocc/blob/main/doc/oodos.md#layouts-of-your-own-ld65s-o816-format)).
From oocc 1.10 (SDK 0.3.0) the start-up code runs the constructors, and a config that links it must have the
constructor table's line in its `FEATURES`, or the link fails with "Unresolved external `__CONSTRUCTOR_TABLE__`".
A copy of 0.3.0's `cfg/oodos.cfg` has it; a config copied from an earlier SDK needs it added:

```
FEATURES {
    CONDES: type = constructor, label = __CONSTRUCTOR_TABLE__, count = __CONSTRUCTOR_COUNT__,
            segment = RODATA, order = decreasing, entrysize = 4;
}
```

Add `build/` to `.gitignore`. Pin the SDK version you build with in your README, so that someone else can build
the same program.

## 6. Building

```
$OO2SDK/bin/cl65 -t oodos -O -m build/PROG.map -Ln build/PROG.lbl -o build/PROG.816 src/*.c os.lib
```

- **OODOS's calls** are in `<os.h>`, with their C functions in `os.lib` (name it last on the line). Write
  `#include <os.h>` with angle brackets: cc65 looks for `"os.h"` only beside your sources. oocc's own
  `<oodos.h>` is a smaller way in (`oodos_call`), and the two can be used together.
- **The C library** is there: `printf`, `malloc`, `fopen` and the rest. Files are OODOS's, with OODOS's paths
  (`SYSTEM:/Data/notes.txt`). `stdout` is the console.
- **Memory:** pointers are 24 bits, and each object lies within one 64 KB bank. A program's code can span several
  banks. The stack is 4 KB unless you ask (`--stack-size`). oocc's [doc/oodos.md](https://github.com/jeffersonjhunt/oocc/blob/main/doc/oodos.md)
  says what each of these means for you.
- **Constructors:** a function marked `__attribute__ ((constructor))` is called before `main()`, once the C library
  is ready (oocc's [spec/abi-65816.md](https://github.com/jeffersonjhunt/oocc/blob/main/spec/abi-65816.md),
  section 13).
- **`-O`** optimises, and puts a small static function inline where it is called (`OOCC_OPT_OFF=Inline` turns that
  off).
- **`-m` and `-Ln`** write the map and the labels, for debugging (section 10). Add `-g` to have static functions'
  names among the labels too.
- **Warnings:** treat them as errors. They are almost always real on this target.

**Graphics and sound with OOGS.** OOGS (One Off Graphics & Sound) is the library for games, in the SDK: include
`<gs.h>`, which brings each of its parts, and name `oogs.lib` on the link line after your sources, as `os.lib` is
named (or give its path, `$OO2SDK/lib/oogs.lib`). The two can be used together.

```
$OO2SDK/bin/cl65 -t oodos -O -o build/GAME.816 src/*.c oogs.lib
```

A program built with `-muldiv` (the north bridge's multiply and divide unit, revision 7, the kit `oo2/0.17`) names
`oogs-muldiv.lib` in its place, OOGS built the same way:

```
$OO2SDK/bin/cl65 -t oodos -O -muldiv -o build/GAME.816 src/*.c oogs-muldiv.lib
```

```c
#include <gs.h>

gs_init(GS_VERSION, 0);                 /* first: refused if this GS isn't the one the program was built for */
gsd_mode(640, 480);                     /* the display */
gsd_buffers(2, 0, 0, GS_I8);            /* front and back buffers, the screen's size */
gsl_begin(0);                           /* a draw list into the back buffer */
gsl_clear(0);
gsl_fill(200, 160, 240, 120, 1);
gsl_text(284, 300, 0, 2, 0, GSL_TRANSP, "Hello, GS");
gsl_submit(GSL_WAIT);
gsd_flip();                             /* shown at the next vertical blank */
gs_shutdown();                          /* everything given back */
```

Each call returns 0 or an error. [examples/gs-hello](../examples/gs-hello) is this as a whole program with its test,
and loads a picture from a file as well. OOGS's [docs/reference.md](https://github.com/jeffersonjhunt/oogs/blob/main/docs/reference.md) and
[docs/drawing.md](https://github.com/jeffersonjhunt/oogs/blob/main/docs/drawing.md) describe the calls above.

- **Transfers** (`gst_`, [docs/transfers.md](https://github.com/jeffersonjhunt/oogs/blob/main/docs/transfers.md)): `gst_upload` and `gst_download`, a rectangle between your
  memory and a surface, by DMA where it pays (`gst_path`); `gst_fload` and `gst_fload_path`, a file on the card
  straight into a surface:

  ```c
  gss_surface *title;
  uint32_t n;
  gss_alloc(640, 480, GS_I8, 0, &title);
  gst_fload_path(title, "GAME:/TITLE.I8", 0, 0, 0, &n);   /* the whole file, its rows top first, a byte a pixel */
  ```
- **Sound** (`gsn_`, [docs/sound.md](https://github.com/jeffersonjhunt/oogs/blob/main/docs/sound.md)): `gsn_open` takes the card; samples for effects
  (`gsn_sample_load` or `_fload`, then `gsn_play`), music (`gsn_music_load` or `_fload`, `gsn_music_play`) and
  streams (`gsn_stream_open`, then `gsn_stream_feed` or `_ffeed` as `gsn_stream_need` asks), every load by DMA.
  The SDK's examples make no sound: OOGS's own tests check it.
- **Scaled columns** (`gsr_`, [docs/rendering.md](https://github.com/jeffersonjhunt/oogs/blob/main/docs/rendering.md)): a *post* is one column of a texture, scaled to a height
  and centred on one row, the view's middle or a horizon the set names: a ray-cast game's walls, a 2.5D game's
  pillars and fronts. `gsr_open` makes a set for a view (the back buffer, or a frame in your memory sent after by
  `gst_upload`), with its tallest height (`hmax`, to 512) and its texels a column (`texh`, 1 to 256); `gsr_tex_open`
  names your texels; and `gsr_cols` draws a whole frame's list of posts (`struct gsr_col`: `x`, `w`, `h`, `tex`) in
  one call, each column by straight code GS makes the first time a height is drawn. A full 320-wide view of walls
  at mid distance takes about 48 ms on the OO-2.

  ```c
  cols[i].x = x;  cols[i].w = 1;  cols[i].h = height;  cols[i].tex = column * 64ul;
  gsr_cols(set, walls, cols, n);           /* a frame's walls, in one call */
  ```
- **Runs** (`gsr_runs`, the same set and textures): a *run* is texels `t0` to `t1 - 1` of a post, drawn where the
  whole post would put them and nothing else, so see-through is a run for each opaque span of a column, not a test
  at each pixel. Each run (`struct gsr_run`) carries its own top row (`top`, or `GSR_TOP_SET` to stand on the set's
  horizon), so an object on a road line or a weapon at the view's bottom is placed anywhere, and its own band of
  rows, `y0` to `y1 - 1`, so a sprite behind a low wall, over a sill, through a window or kept off the rows a
  frame or a status bar covers is clipped by the run, with no cost for the rows left out. A tall run placed off the set's centring is split:
  the rows the scaler holds go at the scaler's speed, and only the rest are drawn a row at a time. Runs suit a few
  sprites a frame, an overlay or a weapon, as rendering.md's times show.

OOGS's code links into the `LIBCODE2` segment, the second library bank, so it takes nothing from your program's
`CODE` nor from the C library's `LIBCODE`: each has a bank of its own, up to 64 KB, as `cl65 -t oodos`'s config places
them. A `.816` has at most 16 segments, so a program linking OOGS has `CODE` to `CODE13` for its own code, not
`CODE14` (oocc's [doc/oodos.md](https://github.com/jeffersonjhunt/oocc/blob/main/doc/oodos.md), "How much code").

**Assembly.** Put a `.s` file among the sources: `cl65 -t oodos` assembles it with ca65 and links it with the C.
Follow oocc's calling convention ([spec/abi-65816.md](https://github.com/jeffersonjhunt/oocc/blob/main/spec/abi-65816.md)),
and assemble for the LARGE model (`-t oodos` does). `asminc/os.inc` names OODOS's calls for ca65. A whole program in
assembly is linked by ld65 with a config of its own, as oocc's doc/oodos.md shows.

## 7. Making a card

An OO-2 card is a FAT card holding OODOS's kernel and its system volume, `SYSTEM.OOF`. `oo2-mkcard` takes a copy of
the released OODOS card and adds your files:

```
$OO2SDK/bin/oo2-mkcard --command PROG=build/PROG.816 build/prog.img
```

- `--command NAME=PATH` puts a program in `SYSTEM:/System/Commands`, so typing `NAME` anywhere runs it. Give a
  folder instead of a file and it goes in as a bundle (`--command PROG.APP=dir`), with its data beside it.
- `--put TO=PATH` puts a data file, or a folder, at `TO` on the system volume.
- `--text TO=PATH` puts a text file there with OODOS's line endings.
- `--run LINE` adds a line to the shell's `Startup`, so the card runs your program at boot (`--run PROG`).
- `--file NAME=PATH` adds a file beside `SYSTEM.OOF`: another OOFS volume, for instance. Make one with
  `mkfs.oofs -s 1M -L Work WORK.OOF`, fill it with `oofs WORK.OOF cp data.bin :data.bin`, add it with
  `--file WORK.OOF=WORK.OOF` and mount it at boot with `--run "MOUNT WORK: WORK.OOF"`.
- `--get SYSTEM.OOF=sys.oof` copies a file off a card, to look at it with `oofs sys.oof ls -l`.

The User's Guide's [chapter 4](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-users-guide/04-making-a-card.md)
explains the card, and [chapter 2](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-users-guide/02-volumes-and-programs.md)
volumes, programs and Startup. To use a real OO-2, write the image to an SD card with any raw writer.

### A font of your own

From OODOS 2.9 the OO-2 has fonts beyond the console's: each a PSF2 file of code page 437's 256 characters, in its
family's folder in `SYSTEM:/System/Fonts`, which programs open and `FONT` makes the console's (the Programmer's
Guide's [chapter 10](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/10-fonts.md)).
`oo2-font` makes one from a bitmap font, a BDF, PCF, OTB or PSF file. The cell must be 8 pixels wide at most and 16
high at most for OODOS to load it, and 8 wide to be the console's.

```
$OO2SDK/bin/oo2-font --preview myfont.png myfont-8x16.bdf build/MYFONT.PSF
```

It says what it did: the family, the cell, and any of code page 437's characters the font lacks (their glyphs are
left blank; `--fill-boxes` draws the box-drawing and block characters a font lacks, and `--strict` refuses one that
lacks any). `--preview` writes a PNG of the 256 glyphs, to look at before putting the font on a card.
`oo2-font --help` lists the rest.

Then put the font and its licence on a card, and install it with the shell's `FONT -I` (the User's Guide's
[chapter 3](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-users-guide/03-commands.md#sh-font)):

```
$OO2SDK/bin/oo2-mkcard --put MYFONT.PSF=build/MYFONT.PSF --put MYFONT.TXT=myfont-LICENSE build/font.img
```

```
SYSTEM:/> FONT -I MYFONT.PSF My Font MYFONT.TXT
SYSTEM:/> FONT My Font
```

`FONT -I` checks the file as OODOS checks a font it loads, copies it into `SYSTEM:/System/Fonts/My Font/` named for
its cell (`8x16.PSF`), and the licence's file beside it; a family already there needs no licence again. `FONT` lists
the families, and `FONT My Font` makes it the console's until the machine restarts (put the line in `Startup`, or
`--run "FONT My Font"`, to keep it). A card on which you have run `FONT -I` keeps the font, since the card is
written through.

Or install it as the card is made, by putting the files where `FONT -I` would, with an `ABOUT.TXT` whose
`Licence:` line is what `FONT`'s list shows (`FONT -I` leaves that column empty; it checks the font, which this
doesn't):

```
$OO2SDK/bin/oo2-mkcard --put "System/Fonts/My Font/8x16.PSF=build/MYFONT.PSF" \
    --put "System/Fonts/My Font/LICENSE.TXT=myfont-LICENSE" \
    --text "System/Fonts/My Font/ABOUT.TXT=myfont-about.txt" --run "FONT My Font" build/font.img
```

The file's name must be its cell, as `oo2-font` reported it.

**A converted font keeps its own licence.** `oo2-font` is MIT, as the rest of the SDK's tools are, but the font it
makes is the original font's work, under the original's licence: carry that licence with it, and check that it
lets you share the font before you share a card with it. A font under the SIL Open Font License with a Reserved Font
Name keeps that name for the original: a converted one needs a name of its own, as OODOS's OO Term, from Terminus,
has.

`FONT -I` needs OODOS 2.9 or later: the card of SDK 0.2.0 and later is. `VERSION.txt` says which OODOS the SDK's
card is; with an earlier SDK, give `oo2-mkcard --base` a card of OODOS 2.9 or later.

## 8. Running it

There are three ways to run a card. They run the same machine.

**The command-line emulator**, `oo2-run build/prog.img`. Your terminal is the OO-2's serial port, COM1, which is a
terminal of its own (from OODOS 2.13): it has its own shell, and you see what OODOS says and what the programs you
start there print. You don't see the screen there, nor what programs started on it print, and what you type
reaches programs as console characters, not as USB keyboard events. A program that takes the display or reads input
events won't start from COM1 (`E_UNSUPP`): start it on the screen from the debugger, with `type PROG\r` (the USB
keyboard). The debugger can press USB keys, move the mouse and save the screen too (section 10). It is the quickest
way to run a program, and tests run the same emulator (section 9). Add `--fast` to run as fast as your computer
can, rather than at the OO-2's 10.23 MHz. The card is written through: what OODOS writes to it stays.

**The Mac app** (ooe-6502's, for macOS): the screen, the USB keyboard and mouse, sound, and a terminal on COM1. It
opens the OO-2 with the latest OODOS card; put your own card in its SD slot from a file. Changes are saved back to
that file.

**The web page**, [the OO-2's emulator at oneoffendeavors.com](https://oneoffendeavors.com/projects/oo-2/emulator/):
the same machine in a browser. Its Settings, SD card, Insert… takes your card image.

Use the Mac app or the web page to see graphics and hear sound.

## 9. Testing automatically

`oo2-test` boots a copy of a card headless, as fast as it can, and follows a script: it presses keys on the USB
keyboard, moves the mouse, types on COM1, waits for text, and checks the screen. The starter's test:

```
# test/starter.test
fail starter: error
wait SYSTEM:/> 
usb STARTER\r
wait starter: ready
key right right right down
key x
sleep 100
pixel 344 248 FC2
pixel 324 248 024
key esc
wait starter: ended at 164,116 after 1 beep
wait-screen starter: ended at 164,116 after 1 beep
wait-screen SYSTEM:/> 
```

| Step | What it does |
|---|---|
| `wait TEXT` | runs until COM1 prints `TEXT`: OODOS's own messages, COM1's shell and programs, and any program's `ESC _` strings |
| `fail TEXT` | fails the test if COM1 ever prints `TEXT` |
| `sleep MS` | runs `MS` milliseconds of the machine's time (not your computer's) |
| `key SPEC...` | presses and releases USB keys: `right`, `esc`, `enter`, `x`, `A`, `ctrl+c`, `$29` (a HID usage) |
| `usb TEXT` | types `TEXT` on the USB keyboard, exactly as written: letters come out in the case given, whatever Caps Lock is (from SDK 0.4; before it, with Caps Lock on at power-up, a `key capslock` first was needed) |
| `type TEXT` | types `TEXT` on COM1, as a terminal would |
| `mouse ARGS` | the USB mouse: `move DX DY`, `to X Y`, `click`, `down`, `up`, `wheel N` |
| `screen-has ROW COL TEXT` | the text screen shows `TEXT` at that row and column (from 0: 30 rows of 80 at 640 x 480, 37 of 100 at 800 x 600) |
| `screen-shows TEXT` | the text screen shows `TEXT` somewhere |
| `wait-screen TEXT` | runs until the text screen shows `TEXT` somewhere, looking every 20 ms of the machine's time; fails after 10 s of it (`--screen-limit MS`) (from SDK 0.4) |
| `cell ROW COL HEX` | that cell's attribute (`AA`), or its character and attribute (`CCAA`) |
| `pixel X Y RGB` | the screen's pixel at `X`, `Y` (from 0, in the screen's mode) is that colour, as the palette writes it (`$0RGB`), in the last finished frame |
| `screen FILE` | saves the screen, the last finished frame, as a picture (PPM), to look at |

In `TEXT`, `\r` is Return, `\e` Esc and `\xHH` any byte. The full list is at the top of `$OO2SDK/bin/oo2-test`.

```
$OO2SDK/bin/oo2-test --transcript build/test.log build/prog.img test/prog.test
```

Its exit status is 0 when every step passed and 1 when one failed, with the step, why, and the end of what was
printed. Each step that runs the machine fails after 60 seconds of your computer's time (`--timeout`). Run it from
`make test`, and in CI.

**The OO-AP.** The machine starts without the OO-AP, the OO-2's optional math card: its slot is empty and `AP_INFO`
says there is no card. `--ooap` fits it, for a test of a program that uses it:

```
$OO2SDK/bin/oo2-test --ooap --transcript build/test.log build/prog.img test/prog.test
```

`oo2-run` passes the emulator's options on, so `oo2-run build/prog.img --ooap` fits it too.

**Keys go where a program reads them.** A program that reads input events (`IN_READ`) gets the USB keyboard's keys
and the mouse: use `key`, `usb` and `mouse`. A program that reads the console (`getchar`, `con_getc`) gets COM1's
characters and, unless another program has taken them, the USB keyboard's: `type` or `usb`. The shell reads the
console, so `usb PROG\r` starts a program on the screen's terminal and `type PROG\r` one on COM1's. A program that
takes the display or reads input events must be started with `usb`.

**What COM1 sees.** From OODOS 2.13 COM1 is a terminal of its own, and `wait` and `fail` read only COM1: OODOS's own
messages, COM1's shell and the programs started there, and every program's `ESC _` strings. What a program started
on the screen prints, and the screen's shell prompt, don't reach it. So a program a test waits on says its lines as
`ESC _` strings too, which the screen never shows (the Programmer's Guide's [`CON_WRITE`](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/03-function-reference.md#os-0103), its escape
codes); the starter's `say()` prints each line on the screen and again for COM1:

```c
printf("%s\n\033_%s\r\n\033\\", line, line);
```

To wait for what the screen's terminal shows, after a program ends for instance, use `wait-screen`, as the
starter's test does for its last line and the prompt. It counts the machine's time, so it waits as long however
fast your computer runs the test.

**The screen.** The text checks read whichever layer is in text mode: the console's, or a program's own text layer.
`pixel` reads the picture itself, sprites and bitmaps included.

**Wait for the frame.** `pixel` and `screen` read the video card's last finished frame. A change to a layer, the
palette or a surface shows only in a frame begun after the next vertical blank, so a check made straight after a
change can see the screen as it was before it. After anything that changes the screen, run the machine about 100 ms
(`sleep 100`, as the starter's test does) before a `pixel` or `screen` step. `sleep` counts the machine's
milliseconds, so it waits as long however fast your computer runs the test.

Sound can't be checked by a test: have the program
count what it played and print it, as the starter does with its beeps.

**Make your program easy to test:** say a line when it is ready and one with its result when it ends, and keep
its logic in functions that a test program can call and check, printing what it finds.

## 10. Debugging

**The emulator's debugger.** Press Ctrl-] in `oo2-run` to stop the machine at a `debug>` prompt. `h` lists the
commands: `x` the registers, `l` disassembles, `f` shows memory, `s` steps, `b` sets a breakpoint, `r` runs on,
`q` quits. Addresses are 24 bits, written `BB:AAAA` or as six hex digits. It can also drive the machine:

- `key SPEC`, `type TEXT` and `mouse ...` press USB keys, type on the USB keyboard and move the mouse, so you can
  give a program that reads input events its keys from `oo2-run`;
- `screen FILE` saves the screen as a picture, and `text` shows the text screen;
- `until TEXT` runs until COM1 prints `TEXT`, and `wait MS` runs that long; then it stops at the prompt again.

`oo2-run build/prog.img --halt` starts at the prompt. ooe-6502's README describes the debugger in "Bring-up tools"
and its scripting in "Running headless".

**Labels.** `-Ln build/PROG.lbl` writes your program's labels, and `oo2-run build/prog.img --symbols build/PROG.lbl`
gives them to the debugger. But they are the addresses the program was linked at, and OODOS moves each segment of a
program to memory of its choosing when it loads it. To find where a function really is, print its address once:

```c
printf("draw at %06lx\n", (unsigned long)draw);
```

The difference from `draw`'s label is the code segment's offset, the same for every function in that segment. Set a
breakpoint at the real address (`b 06:BD2B`) and run on. Run twice from the same boot, a program has loaded at
the same place, so the second run stops there.

**printf.** The console works while your program holds the screen: from OODOS 2.13 what it prints is kept on its
terminal's screen, and shows when the program gives the display back. An `ESC _` string reaches COM1 as it is
written (section 9): `oo2-test`'s `wait` and its `--transcript` see it, though your terminal, in `oo2-run`, hides it
as terminals do.

**When a program faults** (a `BRK`, a `COP`, or Break on the keyboard), OODOS ends it and gives back the screen,
the keyboard and the sound card ([chapter 2](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/02-programs.md)
says how a program ends).

## 11. Where to look for video, sound, input and files

In the [OODOS 2.x Programmer's Guide](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/README.md):

| You want | Read |
|---|---|
| How a program starts, ends, runs others, and shares the machine | [chapter 2, programs](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/02-programs.md) |
| The console: its terminals, size, screen mode, cells and the pointer | [chapter 3, group $01](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/03-function-reference.md#os-0100) |
| Every call, by number | [chapter 3, the function reference](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/03-function-reference.md) |
| os.h's C functions | [chapter 4, the C wrappers](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/04-c-wrappers.md) |
| Files, folders and volumes | [chapter 5, files](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/05-files.md) |
| The keyboard, mouse, gamepads, timers and COM2 | [chapter 7, devices](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/07-devices.md) |
| The screen: surfaces, layers, sprites, drawing | [chapter 8, video](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/08-video.md) |
| Beeps, effects, music, streams, SID tunes and MODs | [chapter 9, sound](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/09-sound.md) |
| The `.816` program format | [chapter 6](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/06-the-816-format.md) |

**A call with a `which` field sets only what it names.** `VID_DISPLAY`, `VID_LAYER`, `IN_CONFIG` and `FS_SETINFO`
take a block whose `which` field names the fields to set (`VDW_`, `VLW_`, `ICW_`, `FSW_`). A field filled in but not
named is ignored, and the call still returns 0, so nothing says it was missed. To give the sprites their images, name
the image surface as well as turning them on:

```c
struct vid_display vd = {0};
vd.which = VDW_SPRITES | VDW_SPRIMG;    /* with VDW_SPRITES alone, sprimg is ignored: sprites with no images */
vd.flags = VDF_SPRITES;
vd.sprimg = images;                     /* a surface of yours, from vid_alloc */
vid_display(&vd);
```

### Moving data: it's DMA

On the OO-2 the big moves of data are DMA's, not the CPU's: files, loads onto the cards, and rectangles of the
screen. A program asks with one call, and doesn't copy the bytes itself.

- **Files, both ways.** [`FS_READ`](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/03-function-reference.md#os-0306)
  and [`FS_WRITE`](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/03-function-reference.md#os-0307)
  move a file's bytes by DMA, between the card, OODOS's sector cache and your buffer; the CPU copies only a 512-byte
  sector that the call starts or ends part way into. The buffer is any of your program's memory, up to 65,535 bytes
  a call within one bank. In C, `fs_read` and `fs_write` (`<os.h>`) are those calls on your buffer, and so are
  `read()` and `write()`, up to 65,535 bytes a call. From oocc 1.13 they return an `ssize_t`, 32 bits, so every
  count comes back as itself and an error is -1: keep it in an `ssize_t` or a `long`, as an `int` cuts a count past
  32,767 back to a negative one (oocc 1.12's `int` result did). From oocc 1.13, `fread()` and `fwrite()` move a
  large request by DMA too: a request at least as large as the stream's buffer (2 KB, or what `setvbuf` gave), or
  one whose bytes cross a bank, goes straight to `FS_READ` or `FS_WRITE` on your memory after what the buffer
  already holds, at most 65,535 bytes a call. Reading 65,535 bytes with one `fread()` costs about what one
  `FS_READ` does: on the emulated OO-2, with a warm cache, about 119,000 cycles, where oocc 1.12's took about
  1,330,000. Smaller requests still go through the buffer, and so does everything on the console's streams, so read
  a file in large pieces when speed matters. oocc's [doc/oodos.md](https://github.com/jeffersonjhunt/oocc/blob/main/doc/oodos.md)
  has the rules. The
  Programmer's Guide's [chapter 5, "How a read and a write move"](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/05-files.md#how-a-read-and-a-write-move)
  has the details and a measurement.
- **Files straight onto a card.** [`VID_FLOAD`](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/03-function-reference.md#os-100d)
  loads an open file into a surface, and [`SND_FLOAD`](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/03-function-reference.md#os-1106)
  into one of the sound card's loads: OODOS reads it a piece at a time and moves each piece to the card by DMA, so
  the file never needs room in your program.
- **Rectangles to and from the screen.** [`VID_WRITE`](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/03-function-reference.md#os-1010)
  puts a rectangle of your memory into a surface, and [`VID_READ`](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/03-function-reference.md#os-1011)
  takes one back, both by DMA ([chapter 8, "Rectangles from memory"](https://github.com/jeffersonjhunt/oodos/blob/main/docs/oodos2-programmers-guide/08-video.md#rectangles-from-memory)).

OOGS's calls over these are `gst_upload`, `gst_download` and `gst_fload` ([docs/transfers.md](https://github.com/jeffersonjhunt/oogs/blob/main/docs/transfers.md)) and its sound loads ([docs/sound.md](https://github.com/jeffersonjhunt/oogs/blob/main/docs/sound.md)).

oodos's own test programs, in [test/oo2/progs](https://github.com/jeffersonjhunt/oodos/tree/main/test/oo2/progs),
are working examples of each group: `vidt.c` for video, `sndt.c` for sound, `devt.c` for input and timers,
`fstest.c` for files.

## 12. Building the SDK itself

You don't need to. If you want to, the scripts are in this repository's [sdk/](../sdk/README.md) folder.
