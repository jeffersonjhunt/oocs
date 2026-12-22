# Releases

How an OODOS release, and the site update that follows it, go out. Each step after acceptance waits for the
owner's word. A release's record is its Gitea release's notes, on its tag, and one entry in the repo's
`CHANGELOG.md`; `oodos`'s releases 2.3.1 and 2.4 are worked examples.

**Nothing is closed before it is accepted** (the owner, 2026-12-11: "we should not be doing a release or closing a
release before its been accepted. The current pattern just ends up killing a release and causing rework."). The owner
uses what a release brings, as a user would, before the release is prepared: preparing (the version, the record, the
full check, the card) comes after the owner accepts it, and the release after that.

## Scope first: agree what is in the release

**Before any work on a release starts, the owner agrees what is in it** (the owner, 2026-12-17: "we used to agree on
what was in a release before we started it"). The coordinator puts the release's milestone to the owner as one list:
each issue in every repo, what a user would notice from it, and the open questions it needs answered. Nothing is
built for the release until the owner agrees the list. A release is sized so a user notices something worth having,
usually two or three steps of a plan, not one: each release costs the same acceptance card, full check, upload and
site update however small it is. Anything that comes up later goes to the next release's milestone unless the
owner says otherwise.

## Once a week: Friday night

**Releases go out once a week, on Friday night** (the owner, 2026-12-18: "adopt a once a week release cadence where we
only push to the website on friday nights. so we build all week but only make a website official release once a
week to save time"). During the week the work goes on as before: issues built and merged, acceptance cards made and
tried, a release prepared once it is accepted. What is public waits for Friday night, in one batch:

- **Friday night, on the owner's word:** every release accepted that week goes out together, by the steps below
  (the tags, the uploads, the Gitea releases, `latest.json`), and the site follows it the same night: staging, its
  checks, then production. One site update a week, however many products were released.
- **During the week**, nothing goes to the release folders, `latest.json` or the live site. Candidates still go to
  the `candidates/` folders for the owner to try.
- **A fix that can't wait** (a released card that loses data, a site that's down) goes out when the owner says, not
  on Friday; it is the exception, and the owner names it.

## 0. Acceptance: the owner uses it first

**Pre-release versions.** Nothing handed to anyone carries a released version. Right after a release, `main` moves to
the next planned version, marked beta: for OODOS the banner and `VER` say `OODOS 2.7 beta build 48`, and
`OS_VERSION` gives 2.7 with `OSVF_DEV` set. If the plan changes (2.6.2, not 2.7), `main`'s version changes with it.
Every card built for anyone to try has a build number of its own, so two cards with one number are the same card.
The first card of a release is built from `main` at its beta build, as it is; only a later card, after a fix that
follows a card already given to the owner, raises the build first, by a one-line commit on `main` (the owner,
2026-12-17: fewer build numbers, less overhead). The release drops "beta", clears `OSVF_DEV` and takes the next
build: `OODOS 2.7 build 49`, as 2.7 was. The Mac app's version stays numeric, as macOS wants, and its build number is already
unique (the build's UTC time); a pre-release build carries a beta label, shown in the window's title and the About
panel (`Version 1.3.1 beta (202612111647)`), which the release build drops. Candidates' folders and files say the
same: `oo-2/oodos/candidates/2.7-beta-b49/oodos2-2.7-beta-b49.img.gz`, `ooe/mac/candidates/1.3.1-beta-<build>/`.
Any other product's first pre-release follows the same pattern: the next version, "beta", a unique build. (The
owner, 2026-12-11.)

1. **Early, for anything new a user sees.** A new program, or a big change to one, goes to the owner at its first
   usable milestone, before later milestones are built on it: a card built from the branch or from `main`, with a
   short list of what to try and the nearest thing that exists to judge it by (EDIT, for a full-screen program).
   What the owner finds is fixed, or written down for later, before the next milestone starts.
2. **The release's acceptance card.** When everything meant for the release is on `main`, a card is built from
   `main` as it is (its beta version and build): the changed suites have passed on each branch, and the pinned `oobasic`'s
   tests run against it. It goes to `https://assets.oneoffendeavors.com/oo-2/oodos/candidates/<v>-beta-b<build>/` (with its
   `.sha256`), never to `latest.json`, with what's new and what to try. It runs first in the real Mac app (step 6
   below), so the owner's time goes on using it, not on finding what a test would.
3. **What the owner finds is fixed on `main`**, by branches as usual, and a new acceptance card, with the next build, goes out.
   This repeats until the owner says the release is accepted. Until then nothing is prepared: no release branch, no
   version, no record.

## 1. Prepare (once the owner has accepted it)

1. A branch `release/<v>` in `oodos`, off `main`.
2. The version and build: "beta" dropped, `OSVF_DEV` cleared, the next build; the banner, `VER` and `OS_VERSION`
   say it; the books' examples match. After the release, `main` moves on to the next version's beta (step 0).
3. The record: the release's notes, written for its Gitea release (what's new for a user, the freeze check since the
   last release: only additions, each with its interface version raised and its book entry; what a user or program of
   the last release notices), and its entry in `CHANGELOG.md`, on the branch: the version, the date and a line or two
   of what it brings.
4. **The full check**, once, in a fresh build folder, with a fresh seed; then the pinned `oobasic`'s tests against
   the candidate.
5. **The card**, from the candidate that passed, in a fresh build folder: `oodos2-<v>.img`, `.img.gz` and
   `.sha256`, and that build's kernel label file, `<OUT>/kernel/BOOT.lbl`, as `BOOT.lbl` (its sum in the same
   `.sha256`): tools that name OODOS's code (oocc's profiler) fetch it instead of rebuilding the kernel. Boot that image on the current kit and check the release's features by hand, and files both ways with
   the last release's card (on a copy).
6. **The real Mac app.** On the build Mac, the candidate card runs in the Mac app users have (the latest released
   version) and in one built from `ooe-6502`'s `main`, driven through the app's window by its UI tests
   (`apps/mac/Tests/OOEUITests`) with real mouse moves, clicks and keys: in EDIT and every other full-screen program
   on the card, the pointer shows and follows the mouse, shortcuts work after the mouse moves and after a click, a
   click doesn't redraw the screen, and each key and cursor move is timed against a limit. Screenshots of each step
   go with the results. Headless suites find causes and guard the everyday gate; the app decides. How to run it (the
   scheme `OODOSCard`, the card named by `TEST_RUNNER_OOE_UI_CARD` with its sha256): `ooe-6502`'s
   `docs/mac-releasing.md`, "An OODOS card in the real app".
7. **The owner checks the final card.** It goes to
   `https://assets.oneoffendeavors.com/oo-2/oodos/candidates/<v>/` (with its `.sha256`), never to `latest.json`, so
   no app picks it up on its own; the owner puts it in with Machine ▸ Insert SD Card…. It differs from the accepted
   card only by its version and record, so this is a quick look, not a second acceptance; anything new the owner finds
   goes back to step 0 and the release branch waits. Release waits until the owner says it is good.

The coordinating session verifies the logs, the diff, the checksums and the app's screenshots before bringing it to
the owner.

## 2. Release (on the owner's word)

1. Merge `release/<v>` into `main` (`--no-ff`), and tag the merge `oodos-<v>`, annotated.
2. Upload to `https://assets.oneoffendeavors.com/oo-2/oodos/<v>/`: the `.img.gz`, the `.img`, `BOOT.lbl` and the
   `.sha256`.
3. Fetch them back over HTTPS and check them against the `.sha256`.
4. Publish the notes as the Gitea release on the tag `oodos-<v>`, with where the card is and its sums.
5. Point `latest.json` at the new card (below), last of all, and fetch it back.

### The latest pointer

In use since 2026-12-09, naming OODOS 2.4: the Mac app 1.2 reads it each time it opens the OO-2. A release adds it
as step 5 of "Release", above.

- `https://assets.oneoffendeavors.com/oo-2/oodos/latest.json`, the release's:

  ```json
  {
    "version": "2.4",
    "kit": "oo2/0.12",
    "url": "https://assets.oneoffendeavors.com/oo-2/oodos/2.4/oodos2-2.4.img.gz",
    "gzipSha256": "<the gzip's sha256>",
    "imageSha256": "<the image's sha256>"
  }
  ```

- **It is the very last write**, after the card is uploaded and verified; then it is fetched back and checked: it
  parses, and its sums match the release's notes. It is served with `Cache-Control: max-age=300` (and its path invalidated
  on the assets site's CDN), so apps see a new one within minutes.
- Beside it, `oodos-v2-latest.img.gz`, a plain copy for people downloading by hand. Apps don't use it: it can't say
  its own checksum or kit.
- A release that needs a new kit also needs a Mac app that carries that kit. Until then, the app keeps the newest
  card for its own kit, and says so.

## 3. The site (on the owner's word)

1. `ooe-6502`, a branch: `apps/web/ui/src/oo2-card.json` names the new card (URL and both sha256s), and the
   end-to-end tests' version words follow. The emulator core is unchanged unless the release needs it.
2. The tests those files map to.
3. **Staging:** the website publishes the OO-2 emulator built from that commit, with the OO-2 page's text for the
   release. Then the OO-2's browser tests and the OO-1's quick ones against staging, and a look by hand.
4. **Production, only on the owner's word:** the same build, then the quick browser tests on the live site.
5. Then merge the branch, and record what is live and how to roll back.
