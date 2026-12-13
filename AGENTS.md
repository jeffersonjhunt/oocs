# Working across the OOCS repositories

Rules for any agent working on the One Off Computer System. The repos are listed in [README.md](README.md).

## Whose rules

- **Each repo's own AGENTS.md wins for its code**: its build, its tests, its interfaces and what is frozen. Read it
  before changing anything there. These rules cover what crosses repos.
- **The owner decides.** Interfaces that are frozen (OODOS 1.0's, OODOS 2.x's at each release, OOFS's format, the
  kits) only grow; anything that would break a caller, or remove something, goes to the owner first, with why.
- **`oocc` is run from here**, as the other core repos are. `ooamp` is changed only when the owner says so.

## Where work is tracked

- **Plans, designs, decisions and the backlog live in Gitea, not in this repository.** Each piece of work is an
  issue in the repository whose code it changes, on the OOCS project board, with its scope, who it's assigned to,
  what it waits on (its dependencies) and its milestone. A long design is a page in the oocs wiki, linked from its
  issue. The owner's decisions are recorded in the issue, quoted, with the date. Finished plans are listed in the
  wiki's archive index; git history keeps them.
- **This repository keeps what belongs with the code:** the code and its tests, the README and CHANGELOG, the
  guides and references, the specs and frozen interfaces, and this file.
- **A branch names its issue** (`feat/123-short-name`), and its pull request says `Closes #123`. `main` is
  protected: the owner merges pull requests, as merge commits, and is the only one who pushes to it.
- New issues use the templates in `.gitea/ISSUE_TEMPLATE/`.

## Branches, merges and remotes

- Work on a branch, in its own worktree, never on `main` and never in another session's checkout.
- **Merge only on the owner's word:** open a pull request for the branch, with what changed and its check's result;
  the owner merges it, as a merge commit. `main` is protected in every repo: only the owner pushes or merges.
- Agents push as their own Gitea accounts (`claude-coord`, `claude-builder`), never with the owner's key.
- Never force-push, rebase, amend or stash. Never delete a branch or a repo, and never move a tag.
- `git add` named paths only. Commit messages say why; write them to a file and commit with `-F`.
- **Gitea is `origin`.** GitHub is a mirror, synced daily by a job: never push to it.
- A pin into another repo points at a commit on that repo's `main`: merge the pinned branch first, by a merge
  commit, then the pin ([docs/repos-and-pins.md](docs/repos-and-pins.md)).

## Testing, in proportion

- While building, run only the suites the change touches.
- **One gate per branch**, at its end (most repos: `tools/check.sh changed`). The full check runs for a release, once.
- No mutation tests, must-fail cases, or pinned sizes, counts or times by default. A measurement is reported, not
  pinned.
- Never loosen a test to make it pass. If one fails, find out whether `main` fails it too, and say so.
- Judge a run by its own log (its result line and exit status), not by a wrapper's exit code. Run gates one at a
  time on a machine.
- A content change (words, a card's name) is a small job: the tests it maps to, nothing more.

## Releases and deploys

- The order is in [docs/releases.md](docs/releases.md): the owner uses and accepts it first, then prepare on a
  release branch, then merge, tag and publish on
  the owner's word.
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
  mirrored publicly on GitHub (oo-1, oo-2, oodos, oofs, ooe-6502 and oocs), and any of the others may be later.

## Coordinating builders

The coordinating session plans, briefs builders, verifies them and brings the result to the owner.

- **A brief stands alone:** the goal, what is already known or ruled out, the branch and worktree, the rules that
  apply, what not to touch, and what to report.
- **Verify, don't relay.** Read the diff, the test logs and any artefact's checksums yourself before telling the
  owner something is ready.
- **Report plainly** to the owner: what changed, how it was tested, what a user would notice, and a recommendation,
  with the question for approval last.
- Keep the board current: each issue's column, assignee and dependencies, and on the issue what is merged, what is
  running and what waits on the owner. A builder is briefed with its issue's number and reports on the issue.
