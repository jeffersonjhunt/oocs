# tools

Scripts the coordinating session uses across repositories. Builds go to `${XDG_CACHE_HOME:-~/.cache}/oocs/`, never
into this repository; local settings (paths outside the repositories) stay out of it too.

- `ooe-gate.sh [COMMIT]`: an ooe-6502 build, per commit, for trying an emulator change in oodos at a desk before it
  merges (`OOE_6502_BUILD`). Prints `EMU=... OOE_6502_BUILD=...`.
  The gates of oodos, oobasic and oogs no longer use it: each takes the emulator at its own pin file.

`gate.sh` is gone (the owner, 2026-12-30), and so is the copy that handed its arguments on. Gates and timed runs go
on the fleet's Actions runner, as oocs's `AGENTS.md` says; anything without a gate there goes to the owner first.
