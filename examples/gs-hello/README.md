# GS hello

The smallest program that uses OOGS (One Off Graphics & Sound), the OO-2's library for games, from the OO-2 SDK
0.4.0 on: it takes the screen, draws a rectangle, its outline and a line of text with one draw list, flips to show
them, and ends at a key. Its test checks the picture's pixels and the console's screen after it.

```
export OO2SDK=/path/to/oo2-sdk-<version>-<platform>
make            # build/GSHELLO.816, linked with oogs.lib
make test       # build/gshello.img, booted headless: test/gshello.test
make run        # the same card in the emulator: Ctrl-], `type GSHELLO\r`, `r`
```

`#include <gs.h>` brings every part of GS; `oogs.lib` on the link line, after the sources, links it.
[docs/oo2-development.md](../../docs/oo2-development.md) section 6 says more, and OOGS's own docs/reference.md and
docs/drawing.md are the reference for each call. MIT licence ([LICENSE](LICENSE)).
