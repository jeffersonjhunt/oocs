> The earlier draft (2026-12-01), kept for history: it is mostly done. The current roadmap is [../roadmap.md](../roadmap.md).

# Roadmap after the split (draft for the owner, 2026-12-01)

Where we are: OODOS 1.0 is released and frozen (tag `oodos-1.0`), live on the site. The 6502 monorepo is
split into `oo-1` (v1.0), `oodos` (v1.0), `ooe-6502` (v1.0) and `oo-2` (README + PORTS.md); 6502 is the archive.
The OO-1 line is done: 1.x gets fixes only, no new features.

The path forward has one goal: **the OO-2 and OODOS 2.x**, with the emulator as the platform both run on.
The phases below are ordered by dependency; the ones marked *parallel* can run beside the main line.

---

## Phase A — Settle the split (small, now)

| Item | Repo | Who | Size |
|---|---|---|---|
| A1. Add the four repos to the GitHub mirror job (links 404 until then) | — | owner | S |
| A2. OO-Amp: build against `oodos` + `ooe-6502` instead of `../6502`; its five clock-header files; take its card builder and seed fixtures; tag OO-Amp 1.0 against OO-1/OODOS 1.0 | ooamp | owner's OO-Amp session | S–M |
| A3. `ooe-6502` `v1.0` tag: leave on 117b000 (recommended) or move to dc813e5 | ooe-6502 | owner decides | — |
| A4. Local checkouts of `oodos`, `oo-1` and `oo-2` (so sessions there load the copied memory) | — | coordinator, on word | S |
| A5. Next site release from `ooe-6502` (proves the new vendor path end to end; no visible change) | the website | coordinator | S |

**Done when:** every repo and OO-Amp builds from its own checkout, and the site has shipped once from `ooe-6502`.

## Phase B — The emulator as a platform (`ooe-6502`)

The OO-2 needs the emulator to run machines it doesn't know about at compile time.

| Item | Size | Notes |
|---|---|---|
| B1. **Clock as config**: the machine file's `clock` line; devices take their clock from the machine; `oo1_clock.h` gone; the web app reads the clock from the loaded machine. Pin the OO-1's three rates; before/after trace comparison | M | Agreed before the split; first because B2 builds on it. `check_clock.py` lands in `oo-1` with it |
| B2. **Machines as config**: the OO-1 is one machine file plus its kit; adding a machine needs no emulator code beyond new device models | M | The road to running the OO-2 |
| B3. **The test API** (`ooe::test_api`): the rig OODOS's and OO-2's tests use, with a separate test-hooks library variant (no ODR layout mismatch) | M | Needed before OODOS 2.x has tests |
| B4. Leftovers: TBSUB 0–8,181; the TL16C552A's `set_cpu_hz`; the two header comments; a small test ROM so the Apple-1/Eater suites stop depending on the 6502 archive | S each | Do alongside B1–B3 |
| B5. Testing retool for `ooe-6502` (see Phase D) | M | |
| B6. *Parallel:* the **Swift Mac client** wrapper | M–L | Independent of B1–B3; can start any time |

**Done when:** the OO-1 runs entirely from its machine file and kit, and a test written against the test API can boot a machine and drive it.

## Phase C — The OO-2 (`oo-2`, design first)

| Item | Size | Notes |
|---|---|---|
| C1. **Kickoff** with the owner: walk `PORTS.md`, decide per item carry as-is / redesign / OO-1 only | S | Start any time; nothing waits on Phase B to *decide* |
| C2. **The big decisions**: CPU (65C816?), clock (10.23 MHz option?), memory (16 MB?), bus width, which cards carry over, real boards vs emulator-first | — | Owner's; the records already lean 65C816 / 16 MB |
| C3. Port the chosen design docs from `oo-1` with history (filter-repo), each marked as the OO-2's starting point | S–M | After C1 |
| C4. The OO-2's design spec (`hw/design.md` for the OO-2) and register map | L | |
| C5. The OO-2 machine file + new device models in `ooe-6502` (65C816 core if chosen) | L | Needs B2; a 65C816 core is the largest single piece |
| C6. The OO-2 ROM BIOS | L | Needs C4, C5 |

**Done when:** the OO-2 boots its own ROM in the emulator.

## Phase D — Testing, per repo (*parallel with B/C*)

Start from the owner's rules: proportional testing, mutants rarely, no incidental figures, measurements as records.

| Item | Repo | Notes |
|---|---|---|
| D1. Audit and delete worthless guard tests (mutant-born, pixel/text pinning) | ooe-6502, oodos | SUNSET13's check stayed in 6502, so it's already gone from the live repos |
| D2. One measurement harness (interrupts and DMA steals excluded) for every timing figure | ooe-6502 | Replaces the two methods that grew up separately |
| D3. Cache the web build when its inputs haven't changed (old R4) | ooe-6502 | |
| D4. Each repo's `check.sh` tiers: quick (minutes) vs release | all | `oo-1` is already minutes |
| D5. Re-measure: a typical change's gate should be a few minutes | all | |

## Phase E — OODOS 2.x (`oodos` main)

| Item | Size | Notes |
|---|---|---|
| E1. The 2.x interface policy: what of 1.0's frozen interface carries forward, what's free to change before 2.0, how 2.x numbers its interfaces | S (decision) | 2.x won't run on the OO-1, so 2.x is free until its own freeze |
| E2. Take the OO-2's register map from `oo-2` (replacing the frozen `oo1/` copy on main; 1.x keeps it on its tag line) | S | Needs C4 |
| E3. Port the BIOS/BDOS/OOLIB/OOUI layers to the OO-2 (65C816 work if chosen) | L | Needs C5/C6 |
| E4. OODOS's tests on the test API | M | Needs B3 |
| E5. GW-BASIC on 2.x: carry, rework or retire | decision | |

## Phase F — Long horizon (*parallel, no dates*)

- The **OO-AP** track (its emulator device, HLE, microcode) — likely an OO-2 card now.
- **Real boards** (the hardware track: H items, the SD word port with the RP2350 design).
- Site: an OO-2 page once something boots.

---

## Questions for the owner

1. **Order:** B1 → B2 → B3 on the emulator while C1/C2 (OO-2 decisions) happen in parallel? *Recommended* — decisions are cheap and unblock C4; the emulator work unblocks C5.
2. **OO-2's CPU:** settle 65C816 (or not) at the kickoff, since it decides the size of C5 and E3.
3. **The Swift Mac client:** start now in parallel, or after Phase B? *Recommended: after B1*, so it's built against machine-file config, not the old constants.
4. **Testing retool timing:** per repo as each repo next gets real work, rather than a separate campaign? *Recommended.*
5. **OO-1 maintenance:** 1.x fixes only on request, on a `1.x` branch in each repo? *Recommended.*
