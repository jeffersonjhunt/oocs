# Working across the OOCS repositories

Rules for any agent working on the One Off Computer System. The repos are listed in [README.md](README.md).

## How work is run

The OOCS repositories follow the **sdlc skill** (code-monkeys, 1.4.1 or later) and its coordination pattern: the work
is tracked in Gitea, agents work under their own accounts, `main` is protected and the owner merges pull requests, and
nothing a user sees is released until the owner has used it and accepted it. These settings switch it on:

<!-- sdlc:begin -->
tracker: gitea
release.model: train
roles.coordinator: claude-coord
roles.builder: claude-builder
<!-- sdlc:end -->

The skill's `references/coordination.md` has the general rules (issues and the board, branches and pull requests,
agent accounts, briefing and verifying builders, acceptance first, pins). What follows is only what is OOCS's own.

## Whose rules

- **Each repo's own AGENTS.md wins for its code**: its build, its tests, its interfaces and what is frozen. Read it
  before changing anything there. These rules cover what crosses repos.
- **The owner decides.** Interfaces that are frozen (OODOS 1.0's, OODOS 2.x's at each release, OOFS's format, the
  kits) only grow; anything that would break a caller, or remove something, goes to the owner first, with why.
- **`oocc` is run from here**, as the other core repos are. `ooamp` is changed only when the owner says so.

## Where work is tracked

- **The OOCS project board** in Gitea holds every repo's issues. Long designs are pages in the **oocs wiki**, linked
  from their issues; finished plans are listed in the wiki's archive index, and git history keeps them.
- New issues use the templates in `.gitea/ISSUE_TEMPLATE/`.
- **This repository keeps what belongs with the code:** the code and its tests, the README and CHANGELOG, the
  guides and references, the specs and frozen interfaces, and this file. No plan files.

## Remotes and pins

- **Gitea is `origin`.** GitHub is a mirror, synced daily by a job: never push to it.
- A pin into another repo points at a commit on that repo's `main`: merge the pinned branch first, then the pin
  ([docs/repos-and-pins.md](docs/repos-and-pins.md)).
- **Shared code runs its dependants' suites.** An oodos change to D-Flat, its port or the shell also runs oobasic's
  `make test-oo2` at that oodos commit; an oobasic change to what it does on OODOS also runs against current oodos
  `main`, not only its pin. An ooe-6502 change to what its test API or kits do (typing, keys, the rig, a kit) runs
  oodos's gate and oobasic's `make test-oo2` against that ooe-6502 commit before it merges: oodos's gate builds
  against ooe-6502's `main`, so otherwise the change breaks oodos unseen.

## Testing, in proportion

- While building, run only the suites the change touches.
- **One gate per branch**, at its end (oodos and ooe-6502: `tools/check.sh changed`; elsewhere the repo's
  AGENTS.md names its gate), run through this repo's `tools/gate.sh`, which holds the machine's gate lock: one gate
  at a time. The full check runs for a release, once.
- **Heavy runs go to a host by default** (oocs#37): oodos's identity, fuzz and ledger runs and its gate, oobasic's
  `make test-oo2`, and ooe-6502's e2e and checks, through `tools/gate.sh --host NAME`, which copies the
  worktree there and runs in this session's image under that host's own lock ([tools/README.md](tools/README.md)
  has the patterns). The hosts are a local setting, never named in a repo.
- **No wall-clock time in a test, gate, bench or profile** (the owner, 2026-12-18). Compare content, never file
  dates, and never check that a clock was set. Tools that stamp a time follow `SOURCE_DATE_EPOCH`, which `tools/gate.sh`
  sets to the fixed test time; a test about dates sets its own clock and says so in its name. When a result varies
  between runs, suspect the clock first.
- No mutation tests, must-fail cases, or pinned sizes, counts or times by default. A measurement is reported, not
  pinned.
- Never loosen a test to make it pass. If one fails, find out whether `main` fails it too, and say so.
- A content change (words, a card's name) is a small job: the tests it maps to, nothing more.

## Releases and deploys

- The order is in [docs/releases.md](docs/releases.md), in two stages. **Released** as soon as a version is done:
  its version on a release branch, one gate, the owner's merge, the tag, and its card on the assets site; not in
  `latest.json` or on the site. **Published** on Friday night, on the owner's word: the last released version gets
  the full process, the Mac app and the owner's acceptance, the full check, its notes, `latest.json` and the site.
- **Release binaries go to the assets site** (`assets.oneoffendeavors.com`), with a `.sha256` beside each, and are
  fetched back and checked. Never to a repo's releases.
- The website goes to staging first. **Production only on the owner's word**, from the coordinating session. Branches
  are merged after production, not before.

## Content

- **Licences** follow [docs/licensing.md](docs/licensing.md): third-party code keeps its licence in its own folder
  and is listed in the repo's `THIRD-PARTY.md`; products carry one statement; the public repositories are the source.
- No text or code from third-party manuals (Digital Research, Microsoft, IBM and others): write from the meaning,
  in our own words.
- `oobasic` is derived from Microsoft's MIT-licensed GW-BASIC: keep its "Derived" and "Partly derived" headers, its
  LICENSE and NOTICE as they are. Keep the font's CC BY-SA credit.
- The names and logos (One Off Endeavors, OOCS, OO-1, OO-2, OODOS and the rest) are One Off Endeavors, LLC's
  trademarks, not under the repos' licences: every repo has a [TRADEMARKS.md](TRADEMARKS.md) that says so, in the
  words of [docs/licensing.md](docs/licensing.md#names-and-logos). The OOE logo is all rights reserved too, and so
  is the OOCS livery (`livery/`, the products' plates and icons): a repo that carries any of it lists it in its
  TRADEMARKS.md. Use the files as they are, by `livery/DESIGN.md`. The Barlow fonts in it keep their SIL Open Font
  License.
- Protected test material is never opened, listed, printed or named; tests use it only where their repo says.
- Nothing private goes in any repo here: no host names, home paths, personal details or credentials. Several are
  mirrored publicly on GitHub (oo-1, oo-2, oodos, oofs, ooap, oocc, oobasic, ooe-6502 and oocs), and any of the
  others may be later.
