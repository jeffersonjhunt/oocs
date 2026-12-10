# Licences: ours and third parties'

How every OOCS repository and product handles licences. Decided by the owner, 2026-12-10. The public repositories
on GitHub are the source, complete and open: that is what every licence we use asks for, and nothing more is done.

## Our own work

Each repository's `LICENSE` covers its own code and assets: Copyright (c) Jefferson J. Hunt, under the MIT License.
Everything not listed as third party (below) is ours, under that licence.

Two exceptions stay as they are: the OOE logo and the OOCS livery are all rights reserved (each repository that
carries them says so in its `LOGO-NOTICE.md`), and the console font keeps its CC BY-SA credit.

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

> Third-party components are covered by their own licences, as stated in their source. All other code and assets
> are Copyright (c) 2024–2026 Jefferson J. Hunt. Released under the MIT License, except the One Off Endeavors logo
> and the OOCS livery, which are all rights reserved. Source: https://github.com/jeffersonjhunt

The owner's wording (2026-12-10). Say "the MIT License" in full: "Hunt, MIT" reads as an employer. A product that
carries neither the logo nor the livery leaves out the "except" clause. The year range runs from the first year to the
latest. The repositories' `LICENSE` files keep the licence's own form.

A component whose licence asks for its text to go with it (the GPL's, for example) keeps that file beside it in the
product, as it is in the repository.

## What is not done

- No source archives beside a release, and no per-release source pointers: GitHub is the archive.
- No copying of source onto cards or into apps.
- No per-project licence review beyond the one check above.
