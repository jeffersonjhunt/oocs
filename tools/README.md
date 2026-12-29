# tools

Scripts the coordinating session uses across repositories. Builds go to `${XDG_CACHE_HOME:-~/.cache}/oocs/`, never
into this repository; local settings (paths outside the repositories) stay out of it too.

- `ooe-gate.sh [COMMIT]`: an ooe-6502 build, per commit, for trying an emulator change in oodos before it merges
  (`OOE_6502_BUILD`), and for oobasic's `make test-oo2` beside an oodos change. Prints `EMU=... OOE_6502_BUILD=...`.
  The gates of oodos, oobasic and oogs no longer use it: each takes the emulator at its own pin file.
- `gate.sh`: no longer the gate tool, only a way to it. The gate tool is a fleet tool now, installed on every
  machine with the skills, and run from there: `~/.config/sdlc/tools/gate.sh LOG CMD...`, and with
  `--host NAME [--sync PATH]...` on another machine. The `README.md` beside it says what it does: the lock, the
  log's `exit N` line, what a host run copies and runs in, the image's Dockerfile and the private settings file.
  This repository's `gate.sh` hands its arguments to the installed tool, so that commands written before the move
  keep working; new ones name the installed tool.

## Host patterns

What is OOCS's own about a run on a host (oocs#37). The gates of oofs, oocc, oodos, oobasic and oogs run on the
fleet's Actions runner, as each repository's `AGENTS.md` says; a run on a host is their fallback, written there.
What stays here: ooe-6502's gate, oobasic's `make test-oo2` beside an oodos change, and timed runs.

Fetch first, here: the host has no key for the remotes, so its copies' `origin/main` is this machine's as last
fetched (a check that fetches says so and goes on). A host run copies the current worktree and the gate tool's own
folder, and nothing of this repository. A command that runs `ooe-gate.sh` from another repository's worktree
therefore names this repository's `tools/` with `--sync`, which copies it to the same path on the host.

- **oobasic's `make test-oo2` beside an oodos change**, from an oobasic worktree at `main`, on the oodos commit P,
  with the emulator at oobasic's pin. Name oodos's folder: the Makefile's default, `../oodos`, is not there beside
  a worktree.

  ```sh
  ~/.config/sdlc/tools/gate.sh --host any --sync ~/workspace/oocs/tools --sync ~/workspace/ooe-6502/.git \
      --sync ~/workspace/oodos/.git --sync ~/workspace/oocc/.git --sync ~/workspace/oofs/.git \
      --sync ~/workspace/ooap/.git ~/.cache/oocs/logs/X.log \
      sh -c 'eval "$($HOME/workspace/oocs/tools/ooe-gate.sh "$(head -c 40 tools/ooe-6502.pin)" | tail -1)"; export EMU OOE_6502_BUILD; make test-oo2 OODOS=$HOME/workspace/oodos OODOS_PIN=P'
  ```
- **ooe-6502's checks**, with the fixtures (`--sync ~/.cache/oocs/fixtures`, the worktree's links copied as links)
  and, for the web steps, a `node_modules` of the host's own where the worktree's link points. Make it once a host,
  and again when `package-lock.json` changes, from the main checkout:

  ```sh
  cd ~/workspace/ooe-6502 && ~/.config/sdlc/tools/gate.sh --host NAME ~/.cache/oocs/logs/X-setup.log \
      sh -c 'cd apps/web/ui && npm ci && npx playwright install chromium webkit'
  ```

  then, from the worktree:
  `~/.config/sdlc/tools/gate.sh --host NAME --sync ~/.cache/oocs/fixtures LOG tools/check.sh changed`.
  These two run nothing of this repository, so they need no `--sync` of its `tools/`.
- **A timed run** names one quiet host (`--host NAME`), runs the baseline and the change back to back in one log,
  and prints the host's settings first: `linux $(uname -r) on <lscpu's model name> using docker <server version>`.

The host's root folder keeps Playwright's browsers with its other caches. The container's `/tmp` goes with it:
ooe-6502's check keeps its step logs there (`CHECK_LOGS`) and loses them when it ends. To keep them, set the folder
under `$HOME` in CMD.
