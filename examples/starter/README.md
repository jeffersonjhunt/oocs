# The starter

A first OO-2 program in C, to copy and change: a ball on the screen that the arrow keys move, a beep for any other
key, and Esc to quit, with the console's screen given back at the end. It uses OODOS's video, input and sound calls,
and reads a terminal's keys on COM1 too, so that a test can drive it.

```
export OO2SDK=/path/to/oo2-sdk-<version>-<platform>
make            # build/STARTER.816
make test       # build/starter.img, booted headless: test/starter.test
make run        # the same card in the emulator: type STARTER (Ctrl-] then q to leave)
```

To see the ball, put `build/starter.img` in the Mac app's SD slot or the web page's (Settings, SD card, Insert…).
[docs/oo2-development.md](../../docs/oo2-development.md) explains each step. MIT licence ([LICENSE](LICENSE)).
