# Releases

How an OODOS release, and the site update that follows it, go out. Each step after preparation waits for the
owner's word. `oodos`'s `hw/future/release-<v>.md` records are worked examples (2.3.1 and 2.4).

## 1. Prepare (on the owner's word)

1. A branch `release/<v>` in `oodos`, off `main`.
2. The version and build: the banner, `VER` and `OS_VERSION` say it; the books' examples match.
3. The record, `hw/future/release-<v>.md`: what's new for a user, the freeze check since the last release (only
   additions, each with its interface version raised and its book entry), what a user or program of the last release
   notices.
4. **The full check**, once, in a fresh build folder, with a fresh seed; then the pinned `oobasic`'s tests against
   the candidate.
5. **The card**, from the candidate that passed, in a fresh build folder: `oodos2-<v>.img`, `.img.gz` and
   `.sha256`. Boot that image on the current kit and check the release's features by hand, and files both ways with
   the last release's card (on a copy).
6. **The real Mac app.** On the build Mac, the candidate card runs in the Mac app users have (the latest released
   version) and in one built from `ooe-6502`'s `main`, driven through the app's window by its UI tests
   (`apps/mac/Tests/OOEUITests`) with real mouse moves, clicks and keys: in EDIT and every other full-screen program
   on the card, the pointer shows and follows the mouse, shortcuts work after the mouse moves and after a click, a
   click doesn't redraw the screen, and each key and cursor move is timed against a limit. Screenshots of each step
   go with the results. Headless suites find causes and guard the everyday gate; the app decides. How to run it (the
   scheme `OODOSCard`, the card named by `TEST_RUNNER_OOE_UI_CARD` with its sha256): `ooe-6502`'s
   `docs/mac-release.md`, "An OODOS card in the real app".
7. **The owner tries it.** The candidate card goes to
   `https://assets.oneoffendeavors.com/oo-2/oodos/candidates/<v>/` (with its `.sha256`), never to `latest.json`, so
   no app picks it up on its own; the owner puts it in with Machine ▸ Insert SD Card…. Release waits until the owner
   says it is good.

The coordinating session verifies the logs, the diff, the checksums and the app's screenshots before bringing it to
the owner.

## 2. Release (on the owner's word)

1. Merge `release/<v>` into `main` (`--no-ff`), and tag the merge `oodos-<v>`, annotated.
2. Upload to `https://assets.oneoffendeavors.com/oo-2/oodos/<v>/`: the `.img.gz`, the `.img` and the `.sha256`.
3. Fetch them back over HTTPS and check them against the `.sha256`.
4. Mark the record released and published, on `main`.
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
  parses, and its sums match the record. It is served with `Cache-Control: max-age=300` (and its path invalidated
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
