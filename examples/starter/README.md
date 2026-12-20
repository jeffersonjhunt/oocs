# The starter

A first OO-2 program in C, to copy and change: a ball on the screen that the arrow keys move, a beep for any other
key, and Esc to quit, with the console's screen given back at the end. It uses OODOS's video, input (the USB
keyboard's events) and sound calls. Its test presses the keys and checks the ball's place on the screen.

```
export OO2SDK=/path/to/oo2-sdk-<version>-<platform>
make            # build/STARTER.816
make test       # build/starter.img, booted headless: test/starter.test
make run        # the same card in the emulator: start STARTER and press keys from the debugger (below)
```

In `make run` your terminal is COM1, a terminal of its own with its own shell (from OODOS 2.13): STARTER takes the
display and the USB keyboard, so it starts on the screen, not there, and the arrow keys you press there aren't the
USB keyboard's. Press Ctrl-], then at the `debug>` prompt `type STARTER\r` (typed on the USB keyboard) and `r` to
run; then Ctrl-] again and `key right` (or `key esc`), `screen ball.ppm` to save the screen, `r` to run on and `q`
to quit. COM1 shows the starter's lines, which it says there for its test. To see the ball and play it with the
keyboard, put `build/starter.img` in the Mac app's SD slot or the web page's (Settings, SD card, Insert…). [docs/oo2-development.md](../../docs/oo2-development.md) explains each step. MIT licence ([LICENSE](LICENSE)).
