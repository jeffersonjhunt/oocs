# Repos and pins

Repos depend on each other by **pins**: a full commit hash of the other repo's `main`, in a file of the repo that
uses it. A build takes the pinned source with `git archive`, never from a checkout, so a pin says exactly what was
built.

## Who pins whom

| Repo | Pins | Where |
|---|---|---|
| `oodos` | `oofs` | `OOFS_PIN`, test/oo2/CMakeLists.txt |
| `oodos` | `oocc` | `OOCC_PIN`, the same file |
| `oodos` | `oobasic` | `OOBASIC_PIN`, the same file |
| `oodos` | `ooe-6502`'s test API, by version | `OODOS_TEST_API_PIN`, the same file: the oldest version its tests take |
| `oodos` | `ooe-6502` | tools/toolchain/ooe-6502.pin: the emulator its check builds unless `OOE_6502_BUILD` names a build |
| `oodos` | `ooap` | oodos2/ooap.pin |
| `oobasic` | `oodos` | `OODOS_PIN`, its Makefile, for its tests under OODOS |
| `oobasic` | `ooe-6502` | tools/ooe-6502.pin |
| `oocc` | `ooe-6502` | util/run816/ooe-6502.pin |
| `oocc` | `ooap` | util/run816/ooap.pin |
| `oocc` | released OODOS cards, and the `oodos` commits they were built from | the `.pin` files in test/oodos/ |
| `oogs` | `oodos`, `oocc` | `OODOS_PIN` and `OOCC_PIN`, its Makefile |
| `oogs` | `ooe-6502` | ci/ooe-6502.pin |
| `ooe-6502` | `ooap` | ooap/ooap.pin |
| `oo-1` | `oocc` | tools/oocc.pin |
| `oocs` | `oocc`, `oodos`, `oofs`, `ooe-6502`, `oogs`, a kit and the released OODOS card | [sdk/pins](../sdk/pins), what each OO-2 SDK is built from |

The files hold the commits: read them there, as a table here would go stale.

`oodos2/Makefile` reads the same oofs, oocc and oobasic lines to build the card. `oobasic` is assembled and linked
by the pinned `oocc` (`oodos`'s `tools/toolchain/oocc.sh oobasic`).

Other links that aren't pins:

- **`ooe-6502` carries the kits** built by `oo-1` and `oo-2`, as frozen folders (`oo1/1.0`, and one under `oo2/`
  for each OO-2 kit), each with a MANIFEST naming its source commit ([kits.md](kits.md)).
- **`oodos` keeps a copy of the OO-2's register map** (`oo2/`), refreshed from an `oo-2` commit by
  `tools/oo2_refresh.py` and checked.
- **The website publishes `ooe-6502`'s web builds** at `/projects/oo-1/emulator/` and `/projects/oo-2/emulator/`,
  each with a `version.txt` naming the commit, the kit and the card.
- **The OODOS cards** the emulators boot are fetched from the assets site and checked by sha256, never bundled.

## Moving a pin

1. Finish the change in the pinned repo on its own branch; test it there.
2. Merge it to that repo's `main` **by a merge commit**, so the commit is reachable from `main`.
3. In the repo that pins it, a branch moves the pin to that commit, builds from a **fresh build folder** (an old one
   can link stale objects across a pin change), runs its gate, and is merged after.
4. A tool-chain pin (`oocc`) is checked by comparing what it builds with the old pin's output, and the difference
   reported; the build number is raised only if the kernel's image changes.
