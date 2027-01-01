# OOCS: the One Off Computer System

OOCS is the umbrella for the One Off computers' core systems: the machines, their operating system, file system,
math co-processor, compiler and BASIC. Each of those lives in its own repository. This one holds what crosses them:
how the repos pin each other, the machine kits, how a release goes out, the SDK and the system's artwork. The
roadmap, the plans and the backlog are on the OOCS board on Gitea, with the long designs in the oocs wiki.

The public pages are at [oneoffendeavors.com](https://oneoffendeavors.com/).

## The repositories

The tables give no current versions: they would be out of date at the next release. A repo's latest release is
its newest tag (`oodos-2.*`, `oocc-*`, `ooap-*`); the OO-2's newest BIOS is its newest kit, the highest-numbered
folder in `ooe-6502`'s `oo2/` (`oo-2`'s `oo2-bios-*` tags stop short of it); what the SDK is built from, its own
version and its kit included, is in [sdk/pins](sdk/pins).

**The core**

| Repo | What it is | State |
|---|---|---|
| `oo-1` | The OO-1: a W65C02S backplane computer, its cards and its ROM BIOS | 1.0, frozen: fixes only. [Page](https://oneoffendeavors.com/projects/oo-1/) |
| `oo-2` | The OO-2: the successor, a W65C816S backplane computer (16 MB, 10.23 MHz), its design and ROM BIOS | Runs in the emulator from its kits, which are in `ooe-6502` ([docs/kits.md](docs/kits.md)). [Page](https://oneoffendeavors.com/projects/oo-2/) |
| `oodos` | OODOS: 1.x (CP/M 3 style, for the OO-1) and 2.x (preemptive, for the OO-2) | 1.0.1 frozen; 2.x is released as its work is done ([docs/releases.md](docs/releases.md)) |
| `oofs` | OOFS: OODOS 2.x's crash-safe file system, as a C library and host tools | Format 1, frozen for OODOS 2.0 |
| `ooap` | The OO-AP: a math co-processor card, its model and data | Its releases are its `ooap-*` tags |

**In OOCS as the system's tools**

| Repo | What it is | State |
|---|---|---|
| `oocc` | The One Off C Compiler: native 65816 C, from cc65 | Its releases are its `oocc-*` tags; it reaches developers in the SDK |
| `oobasic` | OOBASIC: GW-BASIC for the OO-2, in 65816 assembly (derived from Microsoft's MIT-licensed GW-BASIC) | Ships on every OODOS 2.x card |

**Libraries for OO-2 programs**

| Repo | What it is | State |
|---|---|---|
| `oogs` | OOGS: One Off Graphics & Sound, the OO-2's shared library for games and multimedia (graphics, sound, input and timing), linked into each program | No tags; it reaches developers in the SDK, at `OOGS_PIN` in [sdk/pins](sdk/pins) |
| `oogui` | OOGUI: graphical windows, controls and widgets for OO-2 desktop applications, built on OOGS | Being designed |

**Supporting**

| Repo | What it is |
|---|---|
| `ooe-6502` | The emulator, with its web app (the site's OO-1 and OO-2 emulators) and Mac app, and the machines' kits |

**Linked:** `ooamp`, the OO-Amp, an application for the OO-1.

**Ports:** `DOOM`, id Software's DOOM on the OO-2; `wolf`, id Software's Wolfenstein 3D on the OO-2.

## Writing programs for the OO-2

[docs/oo2-development.md](docs/oo2-development.md) takes you from an empty Linux or Mac machine to a C program
running on the OO-2, with the OO-2 SDK (the guide names the latest released): one download per platform, built by
[sdk/](sdk/README.md). The starter program is [examples/starter](examples/starter/README.md), and the smallest
program with OOGS, the games library, is [examples/gs-hello](examples/gs-hello/README.md).

## Where things live

- The OOCS board on Gitea: what's next, in order, each piece of work an issue in the repo it changes; the oocs
  wiki holds the long designs and the archive of finished plans.
- [docs/repos-and-pins.md](docs/repos-and-pins.md): which repo pins which, and how a pin moves.
- [docs/kits.md](docs/kits.md): what a machine kit is, and where to read which is in use.
- [docs/releases.md](docs/releases.md): how a release and a site update go out.
- [docs/licensing.md](docs/licensing.md): licences, ours and third parties', for every repo and product.
- [docs/oo2-development.md](docs/oo2-development.md): writing programs for the OO-2, with the SDK.
- [sdk/](sdk/README.md): how the OO-2 SDK is built; [examples/](examples/): programs to start from.
- [livery/](livery/): the system's artwork (every product's plate, in every format) and its design guide,
  [livery/DESIGN.md](livery/DESIGN.md). All rights reserved ([livery/NOTICE.md](livery/NOTICE.md)).
- [LICENSE](LICENSE): this repository's own work, under the MIT License; [THIRD-PARTY.md](THIRD-PARTY.md): what
  it carries of others' (the Barlow fonts).
- [TRADEMARKS.md](TRADEMARKS.md): the names and logos are One Off Endeavors, LLC's trademarks, not under any
  repository's licence.
- [AGENTS.md](AGENTS.md): how agents work across the repos.
