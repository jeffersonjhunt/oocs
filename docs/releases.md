# Releases

Most of this page is how an **OODOS** release goes out. oocc and the OO-2 SDK are released too, each in fewer steps:
sections 4 and 5. OODOS's goes in two stages:

- **Released**, any day, as soon as a version's work is done: its version, its tag, and its card on the assets site.
- **Published**, on Friday night, on the owner's word: the last released version that isn't yet published gets the full
  process (acceptance in the Mac app, the full check, its notes, `latest.json` and the site).

The owner, 2026-12-22: "2.14 should have went when it was done 'released but not published to the website or
available to users'. Friday we take whatever was the last 'release but not published' and release it to the website
with the full release process. The change was only meant to stop the overhead of doing a full release everyday because
we spent more time releasing than building." A release is cheap; publishing is where the overhead is, so publishing
happens once a week (the owner, 2026-12-18: "only push to the website on friday nights").

A release's record is its Gitea release's notes, on its tag (written when it is published), and one entry in the
repo's `CHANGELOG.md` (written when it is released).

## Scope first: agree what is in the release

**Before any work on a release starts, the owner agrees what is in it** (the owner, 2026-12-17: "we used to agree on
what was in a release before we started it"). The coordinator puts the release's milestone to the owner as one list:
each issue in every repo, what a user would notice from it, and the open questions it needs answered. Nothing is
built for the release until the owner agrees the list. Work that is merged and done ships with the next release even
if it was filed for a later one: the version follows what ships (the owner, 2026-12-21).

## Versions and builds

Nothing handed to anyone carries a released version until it is released. Right after a release, `main` moves to the
next version, marked beta: for OODOS the banner and `VER` say `OODOS 2.15 beta build 102`, and `OS_VERSION` gives
2.15 with `OSVF_DEV` set. Every card built for anyone to try has a build number of its own, so two cards with one
number are the same card. The release drops "beta", clears `OSVF_DEV` and takes the next build: `OODOS 2.14 build
101`. The Mac app's version stays numeric, as macOS wants, and its build number is already unique (the build's UTC
time); a pre-release build carries a beta label in the window's title and the About panel (`Version 1.3.1 beta
(202612111647)`), which the release build drops. Any other product follows the same pattern.

**An early look, for anything new a user sees.** A new program, or a big change to one, goes to the owner at its first
usable milestone, before later milestones are built on it: a card built from the branch or from `main`, in
`https://assets.oneoffendeavors.com/oo-2/oodos/candidates/<v>-beta-b<build>/` (with its `.sha256`), with a short list
of what to try and the nearest thing that exists to judge it by. What the owner finds is fixed, or written down for
later, before the next milestone starts. New interactive UI starts from mockups the owner picks.

## 1. Release (as soon as the version's work is done)

1. A branch `release/<v>` in `oodos`, off `main`.
2. **The version and build:** "beta" dropped, `OSVF_DEV` cleared, the next build; the banner, `VER` and `OS_VERSION`
   say it; the books' examples match. **The record:** `CHANGELOG.md`'s Unreleased section becomes the version's entry,
   with the date and a line or two of what it brings.
3. **One gate:** a run on the fleet's Actions runner of the branch's final commit, the whole gate (no `--args`), as
   AGENTS.md's *Testing, in proportion* says.
4. **The card**, from the branch's head, in a fresh build folder: `oodos2-<v>.img`, `.img.gz` and `.sha256`, and that
   build's kernel label file, `<OUT>/kernel/BOOT.lbl`, as `BOOT.lbl` (its sum in the same `.sha256`): tools that name
   OODOS's code (oocc's profiler) fetch it instead of rebuilding the kernel. Boot the image headless on the current
   kit: `VER` says the release, and a program runs.
5. A pull request "OODOS <v>"; the owner merges it. Then the merge is tagged `oodos-<v>`, annotated.
6. **Upload** to `https://assets.oneoffendeavors.com/oo-2/oodos/<v>/`: the `.img.gz`, the `.img`, `BOOT.lbl` and the
   `.sha256`. Fetch them back over HTTPS and check them against the `.sha256`.
7. `main` moves on to the next version's beta.

A released card is not in `latest.json` and not on the site, and has no Gitea release yet: no app picks it up on its
own. Other repos may use it at once (oocc's card pins, the SDK).

## 2. Publish (Friday night, on the owner's word)

For the last released version not yet published (an earlier unpublished one is skipped, not published too):

1. **The real Mac app.** On the build Mac, the released card runs in the Mac app users have (the latest published
   version) and in one built from `ooe-6502`'s `main`, driven through the app's window by its UI tests
   (`apps/mac/Tests/OOEUITests`) with real mouse moves, clicks and keys: in EDIT and every other full-screen program
   on the card, the pointer shows and follows the mouse, shortcuts work after the mouse moves and after a click, a
   click doesn't redraw the screen, and each key and cursor move is timed against a limit. Screenshots of each step
   go with the results. How to run it (the scheme `OODOSCard`, the card named by `TEST_RUNNER_OOE_UI_CARD` with its
   sha256): `ooe-6502`'s `docs/mac-releasing.md`, "An OODOS card in the real app".
2. **The owner uses it**, as a user would, and accepts it. What the owner finds is fixed on `main` and goes in the
   next release; that one is published instead, or the publish waits a week.
3. **The full check**, once, on the tag, in a fresh build folder, with a fresh seed; then the pinned `oobasic`'s tests
   against it. A failure stops the publish, as in step 2.
4. **The notes,** as the Gitea release on the tag `oodos-<v>`: what's new for a user since the last published
   release, the freeze check (only additions, each with its interface version raised and its book entry), what a
   user or program of the last published release notices, and where the card is with its sums.
5. Point `latest.json` at the card (below), last of all, and fetch it back.
6. **The site** follows the same night (section 3).

The coordinating session verifies the logs, the diff, the checksums and the app's screenshots before bringing each
step to the owner. **A fix that can't wait** (a published card that loses data, a site that's down) is published when
the owner says, not on Friday; it is the exception, and the owner names it.

### The latest pointer

In use since 2026-12-09: the Mac app reads it each time it opens the OO-2. Publishing sets it, as step 5 of
"Publish", above.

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

- **It is the very last write** of a publish, after the card is verified; then it is fetched back and checked: it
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

## 4. oocc

Written from what was done for oocc 1.13.0 (oocc pull request 208).

1. On the owner's word, a branch `release/<v>` in `oocc`, off `main`, in three commits: **the version**, so every
   tool's banner, `__OOCC__` and ca65's `.VERSION` say it, with the README's and the guides' examples;
   **`util/bench/ledger.json`**, written by `bench.py ledger` at that commit, each figure that moved explained
   (reported, not pinned); **the record**, `tools/changelog.sh <v> YYYY-MM-DD`, always with the release's date, to
   make the version's `CHANGELOG.md` entry from `changelog.d/`, its fragments gathered by issue number and removed
   in the same commit, then the entry's summary paragraph and the README's status (oocc#237). `SOURCE_DATE_EPOCH`,
   which the script reads when no date is given, is for its tests and reproducible runs: the gate sets it to the
   fixed test time.
2. **One gate:** a run on the fleet's Actions runner of the branch's final commit, the whole gate (no `--args`), as
   AGENTS.md's *Testing, in proportion* says.
3. A pull request "oocc <v>"; the owner merges it. Then the merge is tagged `oocc-<v>`, annotated.

Nothing is uploaded: oocc reaches developers inside the SDK, so an SDK follows (section 5). It has no Gitea release
until a Friday publish.

## 5. The OO-2 SDK

Written from what was done for SDK 0.6.0 (oocs issue 47, pull request 48); how it is built is in
[sdk/README.md](../sdk/README.md).

1. An issue says what the SDK brings and what each pin moves to. A pin is a commit on its repository's `main`; oocc's
   is a released tag's commit, and the card is a released OODOS card (it need not be published).
2. A branch in `oocs`: [sdk/pins](../sdk/pins) with the pins and `SDK_VERSION`; the guide
   ([oo2-development.md](oo2-development.md)) with the new `V=` and "What's new"; the examples' Makefiles.
3. **Build** all three platforms, then **check each archive on a clean machine** by the guide: its sha256, then the
   starter's and gs-hello's `make test`. The archives uploaded are built at a desk (linux-x86_64, and linux-arm64
   natively on an ARM desk) and on a Mac (macOS), on the owner's word. The runner checks that the archive builds
   natively on Intel: a run of oocs's workflow with `--cmd 'sh sdk/build-linux.sh --out /tmp/sdk linux-x86_64'` on
   the branch's commit ([sdk/README.md](../sdk/README.md#building)). Its sha256 differs from the desk's (the same
   code, linked in another order); each platform's archive gets its own published sha256 (the owner, 2026-12-30).
4. A pull request "SDK <v>". The coordinator **uploads** the archives to
   `https://assets.oneoffendeavors.com/oo-2/sdk/<v>/`, each with its `.sha256`, and fetches them back and checks
   them. The pull request is best merged after the upload, so the guide never names an archive that isn't there.

The SDK has no tag: its version is `SDK_VERSION` in `sdk/pins`.
