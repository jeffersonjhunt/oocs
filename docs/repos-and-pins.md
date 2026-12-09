# Repos and pins

Repos depend on each other by **pins**: a full commit hash of the other repo's `main`, in a file of the repo that
uses it. A build takes the pinned source with `git archive`, never from a checkout, so a pin says exactly what was
built.

## Who pins whom (2026-12-09)

| Repo | Pins | Where | Now |
|---|---|---|---|
| `oodos` | `oofs` | `OOFS_PIN`, test/oo2/CMakeLists.txt | `60b4ca5` |
| `oodos` | `oocc` | `OOCC_PIN`, the same file | `9cd17a7` (tag `oocc-1.0.0`) |
| `oodos` | `oobasic` | `OOBASIC_PIN`, the same file | `bcb3162` |
| `oobasic` | `oodos` | `OODOS_PIN`, its Makefile, for its tests under OODOS | `8029a99` |

`oodos2/Makefile` reads the same lines to build the card. `oobasic` is assembled and linked by the pinned `oocc`
(`oodos`'s `tools/toolchain/oocc.sh oobasic`).

Other links that aren't pins:

- **`ooe-6502` carries the kits** built by `oo-1` and `oo-2`, as frozen folders (`oo1/1.0`, `oo2/0.12`), each with a
  MANIFEST naming its source commit ([kits.md](kits.md)).
- **`oodos` keeps a copy of the OO-2's register map** (`oo2/`), refreshed from an `oo-2` commit by
  `tools/oo2_refresh.py` and checked.
- **`ooe-site` vendors `ooe-6502`'s web builds** into `public/projects/oo-1/emulator/` and
  `public/projects/oo-2/emulator/`, each with a `version.txt` naming the commit, the kit and the card.
- **The OODOS cards** the emulators boot are fetched from the assets site and checked by sha256, never bundled.

## Moving a pin

1. Finish the change in the pinned repo on its own branch; test it there.
2. Merge it to that repo's `main` **by a merge commit**, so the commit is reachable from `main`.
3. In the repo that pins it, a branch moves the pin to that commit, builds from a **fresh build folder** (an old one
   can link stale objects across a pin change), runs its gate, and is merged after.
4. A tool-chain pin (`oocc`) is checked by comparing what it builds with the old pin's output, and the difference
   reported; the build number is raised only if the kernel's image changes.
