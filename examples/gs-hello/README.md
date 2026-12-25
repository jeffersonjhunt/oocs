# GS hello

The smallest program that uses OOGS (One Off Graphics & Sound), the OO-2's library for games, from the OO-2 SDK
0.4.0 on: it takes the screen, draws a rectangle, its outline and a line of text with one draw list, flips to show
them, and ends at a key. From 0.5.0 it also loads a small picture from a file on the card straight to the video card
(`gst_fload_path`, by DMA) and draws it inside the rectangle; the Makefile makes the file, `build/badge.i8`, and puts
it on the card as `SYSTEM:/GSHELLO/BADGE.I8`. Its test checks the screen's pixels, the picture's among them, and the
console's screen after it.

```
export OO2SDK=/path/to/oo2-sdk-<version>-<platform>
make            # build/GSHELLO.816, linked with oogs.lib
make test       # build/gshello.img, booted headless: test/gshello.test
make run        # the same card in the emulator: Ctrl-], `type GSHELLO\r`, `r`
```

`#include <gs.h>` brings every part of GS; `oogs.lib` on the link line, after the sources, links it.
[docs/oo2-development.md](../../docs/oo2-development.md) section 6 says more, and OOGS's own docs/reference.md,
docs/drawing.md and docs/transfers.md are the reference for each call. It makes no sound: OOGS's docs/sound.md has
G4's calls, and OOGS's own tests check them. MIT licence ([LICENSE](LICENSE)).
