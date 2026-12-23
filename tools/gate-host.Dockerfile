# The image tools/gate.sh --host runs a gate in: this session's image (BASE) and what the gates need that it
# lacks, which a session here has added to its own container by hand. gate.sh builds it on the host, named for
# BASE's ID and this file, so a change to either makes a new one.
#
#   cc65               oodos's OODOS 1.x programs (ca65, ld65, ar65)
#   Playwright's       ooe-6502's e2e steps, on Chromium and WebKit; only the system libraries: the browsers are
#   system libraries   the run's own Playwright's (npx playwright install, into the host's cached $HOME)
ARG BASE
FROM ${BASE}
USER root
ARG PLAYWRIGHT=1.64.1
RUN apt-get update \
 && apt-get install -y --no-install-recommends cc65 \
 && npx -y playwright@${PLAYWRIGHT} install-deps chromium webkit \
 && rm -rf /var/lib/apt/lists/* /root/.npm
