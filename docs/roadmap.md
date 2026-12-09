# Roadmap (2026-12-09)

Where we are: the emulator runs machines from their kits, the OO-2 boots its own ROM, and OODOS 2.x is at **2.4**,
live in the site's OO-2 emulator. The earlier plan is in [history/](history/roadmap-after-split-2026-12-01.md).

## Running

- **The Mac app** (`ooe-6502`): the OO-2 at launch, on kit 0.12, running the latest OODOS 2.x through a pointer
  ([releases.md](releases.md#the-latest-pointer-proposed)). Then a Mac app release and the pointer's publication, each
  on the owner's word.

## Next: the OO-AP and OOBASIC's arithmetic

The path to **GW6**, OOBASIC's single-precision arithmetic on the OO-AP card:

1. **APO2:** the OO-AP card on the OO-2, in a new kit, 0.13.
2. **APE6:** the card in the emulator, behind a switch that is off by default.
3. **APD2's scalar half:** single numbers only.
4. **GW6.**

Beside it, `ooap`'s milestones AP5-AP7 (AP5: the transcendental functions and number-to-text conversion), released
as ooap 0.3-0.5. **GW8** follows GW6.

## OODOS 2.x follow-ups

- OOBASIC's random files: each `PUT` writes to the card at once (about 0.14 s).
- A ten-program stress test ran out of a kernel memory pool: look at it before many programs run at once.
- Pipes: deferred.
- Six test programs still link through `mk816.py`; moving them to oocc's linker is a small cleanup.
- For `oocc`, optional: let its linker handle data stored in one place and copied to another at start-up.

## The site

- The OO-2 page's launch picture still shows OODOS 2.0.
- The Mac app's page, when the app is released.
- An OOCS page at the top level, linking everything here.

## Housekeeping

- One flaky OO-2 browser test (the debugger's).
- Two old unmerged branches: `ooe-6502` `docs/ooap-plan`, `oo-2` `feat/apo1-ooap-pointer`.

## Long horizon (no dates)

- Real OO-2 boards: the hardware track.
- The OO-AP's later microcode work.

## The recommended order

1. Finish and release the Mac app.
2. The OO-AP path to GW6.
3. The small OODOS follow-ups, bundled into a 2.5 when GW6 is ready.
