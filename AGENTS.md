# Working across the OOCS repositories

Rules for any agent working on the One Off Computer System. The repos are listed in [README.md](README.md).

## What this is

- **Goal:** OOCS is the umbrella for the One Off computers' core systems. This repository holds what crosses the
  repos: these rules, how the repos pin each other, the machine kits, how a release goes out, the SDK and the
  artwork. It is the **hub**: the other OOCS repos take their rules for tracking, roles, the owner and the
  machine from here, and write only their own build, tests and gate.
- **Out of scope:** each repo's own code and its interfaces (its own AGENTS.md); `ooamp`, changed only on the
  owner's word; the roadmap and plans, which are on the board and in the wiki, not in files.
- **Stage:** open for extension, closed for change. Until something has been published it is not yet real and
  can still be changed. Once published it is only extended, not changed (in most cases; an exception is the
  owner's to make). *Whose rules* lists what is frozen today.
- **Source of truth:** the code and the frozen specs in each repo for what the system does; the OOCS board for
  what is planned and decided; [docs/releases.md](docs/releases.md) for how a release goes out.

## How work is run

The OOCS repositories follow the **sdlc skill** (code-monkeys, 1.14.0 or later) and its coordination pattern: the work
is tracked in Gitea, agents work under their own accounts, `main` is protected and the owner merges pull requests, and
nothing a user sees is released until the owner has used it and accepted it. These settings switch it on:

<!-- sdlc:begin -->
tracker: gitea
release.model: train
roles.coordinator: claude-coord
roles.builder: claude-builder
skill.min_version: 1.14.0
setup.roles: coordinated
setup.model: none
setup.accepted: 2026-12-25
<!-- sdlc:end -->

`setup.model: none`: OOCS is modelled on no other project. Projects modelled on it copy all of this file's
*How work is run*, *Where work is tracked* and *Testing, in proportion*, and say what they leave out.

A new session starts with the skill's `setup.py arrive`, which prints the machine's environment sheet and the
owner's house rules. **Coordinated** means a coordinator plans, briefs, verifies and reports under
`roles.coordinator`, and builders build under `roles.builder`: the token a session was given is its role.

The skill's `references/coordination.md` has the general rules (issues and the board, branches and pull requests,
agent accounts, briefing and verifying builders, acceptance first, pins). What follows is only what is OOCS's own.

**Every report to the owner ends with the same three lines:** what is running now (a line a repo, or "idle"), what
is waiting on the owner (the pull requests, in merge order), and what could start. The owner asked where things
stood 25 times in nine days (the harvest of 2026-12-25, oocs issue 49).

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

## Environment

What OOCS uses from the machine's environment sheet (`~/.config/sdlc/environment.md`), which holds the addresses
and file names this file must not:

- **the forge** and the two agents' accounts, with the token and board settings files it names;
- **the build hosts** behind the Actions runner, a local setting, never named in a repo;
- **the Mac build and test host**, for the Mac app at a publish;
- **the assets site** for release binaries;
- **the GitHub mirror**, which a job feeds.

## Remotes and pins

- **Gitea is `origin`.** GitHub is a mirror, synced daily by a job: never push to it.
- A pin into another repo points at a commit on that repo's `main`: merge the pinned branch first, then the pin
  ([docs/repos-and-pins.md](docs/repos-and-pins.md)).
- **Shared code runs its dependants' suites.** An oodos change to D-Flat, its port or the shell also runs oobasic's
  `make test-oo2` at that oodos commit; an oobasic change to what it does on OODOS also runs against current oodos
  `main`, not only its pin. **The emulator is pinned:** oocc, oodos, oobasic and oogs each name an ooe-6502
  commit in a pin file of their own, and an ooe-6502 change reaches one of them only when its pin moves, which is a
  commit in that repository gated with no names (the whole gate). ooe-6502 gates on the runner too. To try an
  ooe-6502 change in oodos before it merges, push an oodos branch whose pin file names the ooe-6502 commit and gate
  it on the runner; at a desk, oodos's check takes that build as `OOE_6502_BUILD`.
- **Siblings come from the forge at their pins,** never from a clone beside the worktree.

## Testing, in proportion

- While building, run only the suites the change touches.
- **One gate per branch**, at its end; after a small fix, rerun only what it touches. Each repo's AGENTS.md names
  its gate. The full check runs for a release, once.
- **The gate of record is a run on the fleet's Actions runner** for oofs, oocc, oodos, oobasic, oogs and ooe-6502
  (the owner, 2026-12-28): the branch is pushed, then the sdlc skill's `forge.py gate start REPO --ref BRANCH --sha
  SHA --args "NAMES"` and `forge.py gate wait REPO RUN --limit SECONDS` (0 passed, 1 not passed, 4 the limit: wait
  again). The run tests the pushed commit, not a worktree. **The agent names what it tests**, from the repo's own
  way of saying what changed (oocc's and oodos's `changed --list`; oobasic's and oogs's suites). The mark `gate` on
  the commit records the names, and the owner reads it at the merge; a run with `--cmd` is a try and marks nothing.
  - **No `--args`, the whole gate, never a short list,** for a change to the gate's own files (the check script,
    its map, the workflow, `tools/builder/Dockerfile`), a move of any pin (the emulator's, a sibling's), and a
    change to code every suite runs (a library's modules, the interpreter's assembly). When unsure, no args. This
    wins over a repo's own `AGENTS.md` or map that says less, until its follow-up is done.
  - **A job's checkout is one commit:** no history, no `origin/main`, root-owned, no Docker (oofs's and oocs's
    workflows ask for the build host's), nothing left from an earlier run. What needs history (what changed, oocc's changelog check) is a desk check, and the run prints
    `NOT run:` for it.
  - **A desk run is a quick check, not the gate.** Desk state (an old build folder, a cache, a variable in the
    shell) can make it pass on stale inputs; the runner starts clean every time.
  - **One gate run on a pull request's final commit,** not several.
- **The runner's jobs** (gate scaffold 4, sdlc 1.14.0; the owner, 2026-12-30): **an ordinary gate shares its
  host with one other job,** holding the host's gate lock shared. **Each job is capped at 12 cores and 14 GB,** a
  quiet one too: `nproc` still says 24, so a build that sizes itself by `nproc` uses at most 12.
- **A tool a gate needs goes in that repo's own `tools/builder/Dockerfile`,** by a pull request to that repo
  (house rule 41). Nothing is added to the runner, its image or a build host for one project, and no
  credential goes into a gate job. Another base image, or anything about the registry or the runners, goes to the
  owner.
- **Timed runs go on the runner too** (the owner, 2026-12-28), **and ask for a quiet host** (the owner,
  2026-12-30): `forge.py gate start REPO --ref B --sha S --cmd '<the bench>' --quiet-host`, or `/gate/gate-quiet
  CMD...` around the one timed step inside a command. Nothing else runs on the host while it has it. A timing taken
  without asking ran beside another job and is not comparable. The job starts clean; a custom command leaves no
  mark, which is right for a measurement. A job is cut off at 90 minutes, its wait for the lock included, so the
  command has about an hour. A job's checkout is one commit, so a baseline against a change is two runs. Figures
  taken before the caps and the quiet host (through `gate.sh`, or on the runner before 2026-12-30) are not
  comparable with those taken now: take the baseline again. Take a figure twice before trusting it (the runner's
  spread is not measured yet). The results name the host's settings: "linux <kernel> on <CPU> using docker <version>".
- **If the runner is down, tell the owner.** There is no fallback.
- **`gate.sh` is gone** (the owner, 2026-12-30: "we are DONE with gate.sh, nothing uses it, it needs to die"). It
  only prints an error. Anything without a gate on the runner (oocs's SDK archives for upload, anything in oo-2, a
  check on a second architecture, a run that needs more than about an hour) goes to the owner first, before it starts.
  The runner builds the SDK's linux-x86_64 archive only, to check that it builds natively on Intel (its sum differs
  from the desk's, and each platform's archive gets its own published sha256); the archives uploaded come
  from a desk (Linux) and a Mac (macOS), on the owner's word ([sdk/README.md](sdk/README.md#building)).
- **oobasic's `make test-oo2` beside an unmerged oodos change:** push an oobasic branch whose `OODOS_PIN` names the
  oodos commit (any pushed commit can be fetched by its id), and gate that branch on the runner.
- **One review round per pull request** (the owner, 2026-12-28). Only a finding that means a wrong or unsafe
  result blocks the merge; the rest go to one follow-up issue, not another builder round. No fresh review of fix
  commits.
- **No wall-clock time in a test, gate, bench or profile** (the owner, 2026-12-18). Compare content, never file
  dates, and never check that a clock was set. Tools that stamp a time follow `SOURCE_DATE_EPOCH`, which the gate sets
  to the fixed test time; a test about dates sets its own clock and says so in its name. When a result varies
  between runs, suspect the clock first.
- No mutation tests, must-fail cases, or pinned sizes, counts or times by default. A measurement is reported, not
  pinned.
- **A new test is named before it is written.** An issue whose work adds tests lists each one and the real failure
  it guards under "Tests", agreed with the scope, and the builder's brief carries the same list. (The harvest of
  2026-12-25: the owner had to ask what a test proved thirteen times in five days.)
- Never loosen a test to make it pass. If one fails, find out whether `main` fails it too, and say so.
- A content change (words, a card's name) is a small job: the tests it maps to, nothing more.
- **The time budget is what a gate takes today** (the owner, 2026-12-25: the real figures, not a target). On the
  old gate tool, before the move to the runner, a passing branch gate took, at the median of its recent runs:
  oodos 9 minutes, oobasic 9, ooe-6502 10, oocc 13; oobasic's `make test-oo2` beside an oodos change, 9 more.
  These are from the gate logs on 2026-12-25, they include any wait for the lock, and they are reported, not
  pinned: no test checks them. A gate that runs to several times its figure is said to the owner, with what it was
  waiting on, not waited out in silence. The full check for a release has not been measured.

## Releases and deploys

- The order is in [docs/releases.md](docs/releases.md), in two stages. **Released** as soon as a version is done:
  its version on a release branch, one gate, the owner's merge, the tag, and its card on the assets site; not in
  `latest.json` or on the site. **Published** on Friday night, on the owner's word: the last released version gets
  the full process, the Mac app and the owner's acceptance, the full check, its notes, `latest.json` and the site.
- **An SDK follows a release a port waits on.** When a port (One Off Doom, One Off Wolfenstein) is waiting on an
  oocc release or an OOGS change, an SDK that carries it is released next, without the owner having to ask, and
  the report of the release names that SDK. The owner, 2026-12-25: "where is the next SDK with OOGS in it, both wolf
  and doom are now stuck waiting on a new SDK and OOGS items."
- **An application for OODOS 2.x ships as one bundle,** `NAME.APP`, with its program and its data inside, not as
  loose files (`oo2-mkcard --command NAME.APP=dir`). The owner said it in two projects: One Off Stax, 2026-12-16,
  and One Off Doom, 2026-12-19: "remember how oodos applications are bundled into APPs so it should be DOOM.APP
  with everything inside it."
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
  mirrored publicly on GitHub (oo-1, oo-2, oodos, oofs, ooap, oocc, oobasic, ooe-6502, oogs and oocs), and any of the
  others may be later.
