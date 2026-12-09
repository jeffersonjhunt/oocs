# tools

Scripts the coordinating session uses across repositories. Builds go to `${XDG_CACHE_HOME:-~/.cache}/oocs/`, never
into this repository; local settings (paths outside the repositories) stay out of it too.

- `ooe-gate.sh [COMMIT]`: an ooe-6502 build, per commit, for oodos's `tools/check.sh` and oobasic's `make test-oo2`.
  Prints `EMU=... OOE_6502_BUILD=...`.
- `site-scan.sh TAG DIST [OUT]`: the protected-material scan of a site build before a deploy (`PROTECTED` names the
  protected files' folder).
- `gate.sh LOG CMD...`: runs a check under the one lock (`${XDG_CACHE_HOME:-~/.cache}/oocs/gate.lock`), so only one
  heavy check runs on the machine at a time, and writes its output and an `exit N` line to LOG. Judge a run by
  that line and the log's own result.
