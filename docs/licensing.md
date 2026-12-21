# Licences: ours and third parties'

How every OOCS repository and product handles licences. Decided by the owner, 2026-12-10. The public repositories
on GitHub are the source, complete and open: that is what every licence we use asks for, and nothing more is done.

## Our own work

Each repository's `LICENSE` covers its own code and assets: Copyright (c) Jefferson J. Hunt, under the MIT License.
Everything not listed as third party (below) is ours, under that licence. **oocc is the exception:** its `LICENSE` is
the zlib licence, kept from cc65, which it is derived from.

Two exceptions stay as they are: the OOE logo and the OOCS livery are all rights reserved (each repository that
carries them says so in its `TRADEMARKS.md`), and the console font keeps its CC BY-SA credit.

## Names and logos

The names and logos are One Off Endeavors, LLC's trademarks: not free, and not to be used without its express
written consent (the owner, 2026-12-10). The MIT License covers the code, not them. Every repository has a
`TRADEMARKS.md` that says so, in these words:

> One Off Endeavors, OOCS, OO-1, OO-2, OODOS, OOFS, OOBASIC, OOGS, OOGUI, OO-AP, OOCC, One Off Emulator, and their logos and
> livery, are trademarks of One Off Endeavors, LLC. They are not covered by the MIT License and may not be used
> without express written permission from One Off Endeavors, LLC, except to refer accurately to these projects. A
> modified version may not use these names or logos.

That paragraph comes first. A repository that carries the logo or the livery then lists those files, all rights
reserved (this repository's [`TRADEMARKS.md`](../TRADEMARKS.md) and [`livery/NOTICE.md`](../livery/NOTICE.md)); the
Barlow fonts keep their SIL Open Font License, and the console font its CC BY-SA credit. Each README's licence
section points to it, and a product that bundles notices (the Mac app, the SDK) carries it beside its `LICENSE`.

## Third-party code and assets

- **They keep their licence where they live:** in their own folder, with their licence file beside them, and their
  files' headers as found.
- **Each repository has one `THIRD-PARTY.md`:** a short table of what was taken, from where, under which licence,
  and in which folder. It is updated when something is taken in, and that is the only bookkeeping.
- **Before taking something in,** one check: its licence allows our use. A permissive licence (MIT, BSD, zlib,
  public domain) is fine anywhere. A copyleft one (the GPL and the like) stays in its own folder, so the rest of the
  repository keeps its own licence.

## What a product carries

A product (the Mac app, the web pages, the OODOS card, the SDK) carries one statement, in its About box, page footer
or a `NOTICE.TXT`:

> Third-party components are covered by their own licences, as stated in their source. All other code is
> Copyright (c) 2024–2026 Jefferson J. Hunt. Released under the MIT License. One Off Endeavors, OOCS, OO-1, OO-2,
> OODOS and One Off Emulator, and their logos, are trademarks of One Off Endeavors, LLC, used only with its written
> permission. Source: https://github.com/jeffersonjhunt

The owner's wording (2026-12-10), word for word in every product. Say "the MIT License" in full: "Hunt, MIT" reads
as an employer. The year range runs from the first year to the latest. The repositories' `LICENSE` files keep the
licence's own form.

A component whose licence asks for its text to go with it (the GPL's, for example) keeps that file beside it in the
product, as it is in the repository.

## What is not done

- No source archives beside a release, and no per-release source pointers: GitHub is the archive.
- No copying of source onto cards or into apps.
- No per-project licence review beyond the one check above.
