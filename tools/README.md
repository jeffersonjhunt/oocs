# tools

Scripts the coordinating session uses across repositories. Builds go to `${XDG_CACHE_HOME:-~/.cache}/oocs/`, never
into this repository; local settings (paths outside the repositories) stay out of it too.

- `ooe-gate.sh [COMMIT]`: an ooe-6502 build, per commit, for trying an emulator change in oodos before it merges
  (`OOE_6502_BUILD`). Prints `EMU=... OOE_6502_BUILD=...`.
  The gates of oodos, oobasic and oogs no longer use it: each takes the emulator at its own pin file.
- `gate.sh`: no longer the gate tool, only a way to it. The gate tool is a fleet tool now, installed on every
  machine with the skills, and run from there: `~/.config/sdlc/tools/gate.sh LOG CMD...`, and with
  `--host NAME [--sync PATH]...` on another machine. The `README.md` beside it says what it does: the lock, the
  log's `exit N` line, what a host run copies and runs in, the image's Dockerfile and the private settings file.
  This repository's `gate.sh` hands its arguments to the installed tool, so that commands written before the move
  keep working; new ones name the installed tool.

## Host patterns

What is OOCS's own about a run on a host (oocs#37). The gates of oofs, oocc, oodos, oobasic and oogs run on the
fleet's Actions runner, as each repository's `AGENTS.md` says, and so do timed runs and oobasic's `make test-oo2`
beside an oodos change. What is left on the gate tool is listed in oocs's `AGENTS.md`; the pattern kept here is
ooe-6502's checks, until its gate moves.

Fetch first, here: the host has no key for the remotes, so its copies' `origin/main` is this machine's as last
fetched (a check that fetches says so and goes on). A host run copies the current worktree and the gate tool's own
folder, and nothing of this repository. A command that runs `ooe-gate.sh` from another repository's worktree
therefore names this repository's `tools/` with `--sync`, which copies it to the same path on the host.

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

The host's root folder keeps Playwright's browsers with its other caches. The container's `/tmp` goes with it:
ooe-6502's check keeps its step logs there (`CHECK_LOGS`) and loses them when it ends. To keep them, set the folder
under `$HOME` in CMD.
