# Roadmap (2026-12-09)

Where we are: the emulator runs machines from their kits, the OO-2 boots its own ROM, and OODOS 2.x is at **2.4**,
live in the site's OO-2 emulator. The earlier plan is in [history/](history/roadmap-after-split-2026-12-01.md).

## Running

- **The OO-2 SDK:** C programs with oocc, built on a Mac or Linux machine using the Python the OS ships, from one
  download per platform, with a guide and a starter program. Then `mk816.py` is retired: its last programs move to
  oocc's linker.
- **Developing on the OO-2 itself,** in parallel: D-Flat, EDIT, the BASIC IDE, oocc on the machine, the C and
  assembly IDE ([plans/on-oo2-development.md](plans/on-oo2-development.md)).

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
- For `oocc`, optional: let its linker handle data stored in one place and copied to another at start-up.

## The site

- The OO-2 page's launch picture still shows OODOS 2.0.

## Housekeeping

- One flaky OO-2 browser test (the debugger's).
- Two old unmerged branches: `ooe-6502` `docs/ooap-plan`, `oo-2` `feat/apo1-ooap-pointer`.

## Long horizon (no dates)

- Real OO-2 boards: the hardware track.
- The OO-AP's later microcode work.

## The recommended order

1. The OO-2 SDK and its guide.
2. The OO-AP path to GW6.
3. The small OODOS follow-ups, bundled into a 2.5 when GW6 is ready.

Developing on the OO-2 itself runs beside all three.
