# tools

Scripts the coordinating session uses across repositories. Builds go to `${XDG_CACHE_HOME:-~/.cache}/oocs/`, never
into this repository; local settings (paths outside the repositories) stay out of it too.

- `ooe-gate.sh [COMMIT]`: an ooe-6502 build, per commit, for oodos's `tools/check.sh` and oobasic's `make test-oo2`.
  Prints `EMU=... OOE_6502_BUILD=...`.
- `gate.sh LOG CMD...`: runs a check under the one lock (`${XDG_CACHE_HOME:-~/.cache}/oocs/gate.lock`), so only one
  heavy check runs on the machine at a time, and writes its output and an `exit N` line to LOG. Judge a run by
  that line and the log's own result.
- `gate.sh --host NAME [--sync PATH]... LOG CMD...`: the same, on another machine (oocs#37), so a heavy check
  doesn't hold this machine's lock. Below.

## Running a gate on a host

`gate.sh --host NAME` runs CMD on the host NAME, under that host's own lock (`gate.lock` in its root folder), and
streams the output into LOG here, which ends with `exit N` as a local run does. The run:

1. **Takes the host's lock** first, and holds it to the end: one run at a time on each host.
2. **Copies** to the host, at the same absolute paths under its root folder, with rsync:
   - the current directory's git worktree (the directory itself, outside git), and its repository's `.git`, which
     a worktree's `.git` points into;
   - this repository's `tools/`, so the run has `ooe-gate.sh` and the image's Dockerfile;
   - each `--sync PATH`: another repository's `.git` that the command reads (by `git archive` or a clone), a
     fixture folder, a cache.

   Directories named `build`, `build-*`, `.build`, `node_modules` and `__pycache__`, and `*.o` files, are left out:
   they are this machine's CPU's, and the host builds its own (it is x86_64; this machine may not be). A symlink of
   those names is copied as a link. The copy is kept the same as here, but what is left out is never deleted, so the
   host's builds and `node_modules` stay between runs. Every path must be under `$HOME`.
3. **Runs** CMD in a container on the host: `docker run --rm` of this session's image, with what the gates need
   that it lacks added ([gate-host.Dockerfile](gate-host.Dockerfile); built on the host the first time, named for
   the image and the file). The image is pulled when the host lacks it. In the container:
   - the root folder's `$HOME` is mounted at `$HOME`, so every path is what it is here, and the run is in the same
     directory, as the same user;
   - the host's Docker socket is mounted, with its group, so a `docker run` inside CMD runs on the host;
     `HOST_WORKSPACE` and `HOSTPATH` are set so that the image's `hostpath` gives the host's path of a workspace path,
     for a bind mount (ooe-6502's WebAssembly build);
   - `SOURCE_DATE_EPOCH` is the fixed test time, as here. Nothing else of this environment goes there: set what CMD
     needs in CMD (`sh -c '...'`).

Nothing is installed on a host: it needs Docker, rsync, flock and key login. The root folder stays as the host's
cache (copies, builds, `node_modules`, Playwright's browsers); it can be deleted at any time, and is made again.

**The settings** are private, in `${OOCS_HOSTS:-~/.config/oocs/hosts.env}`, read with `.`:

```sh
host_NAME=USER@HOST                 # one line a host; NAME is what --host takes
GATE_IMAGE=REGISTRY/IMAGE:TAG       # this session's image
GATE_PULL_CONFIG='~/DIR'            # the host's Docker config with the registry's pull credential (if it needs one)
GATE_ROOT=oocs-gate                 # the root folder, in the host user's home (the default)
```

**Patterns.** Fetch first, here: the host has no key for the remotes, so its copies' `origin/main` is this
machine's as last fetched (a check that fetches says so and goes on). `G=~/workspace/oocs/tools`.

- **oodos's gate**, from the worktree, against an ooe-6502 build the host makes for itself (never this machine's
  `~/.cache/oocs/ooe/<sha>`):

  ```sh
  $G/gate.sh --host NAME --sync ~/workspace/ooe-6502/.git --sync ~/workspace/oocc/.git --sync ~/workspace/oofs/.git \
      --sync ~/workspace/oobasic/.git --sync ~/workspace/ooap/.git ~/.cache/oocs/logs/X.log \
      sh -c 'eval "$($HOME/workspace/oocs/tools/ooe-gate.sh | tail -1)"; export EMU OOE_6502_BUILD; tools/check.sh changed'
  ```
- **oobasic's `make test-oo2`**: the same, with `--sync ~/workspace/oodos/.git` too, and `make test-oo2` for
  `tools/check.sh changed`.
- **ooe-6502's checks**, with the fixtures (`--sync ~/.cache/oocs/fixtures`, the worktree's links copied as links)
  and, for the web steps, a `node_modules` of the host's own where the worktree's link points. Make it once a host,
  and again when `package-lock.json` changes, from the main checkout:

  ```sh
  cd ~/workspace/ooe-6502 && $G/gate.sh --host NAME ~/.cache/oocs/logs/X-setup.log \
      sh -c 'cd apps/web/ui && npm ci && npx playwright install chromium webkit'
  ```

  then, from the worktree: `$G/gate.sh --host NAME --sync ~/.cache/oocs/fixtures LOG tools/check.sh changed`.

The container's `/tmp` goes with it: a check that keeps its step logs there (ooe-6502's `CHECK_LOGS`) loses them
when it ends. To keep them, set the folder under `$HOME` in CMD; it stays in the host's root folder.
