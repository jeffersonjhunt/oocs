#!/bin/sh
# check.sh: the hub's own check, the default command of its gate on the fleet's Actions runner
# (.gitea/workflows/gate.yaml; the runbook is tools/builder/README.md). It is quick and reads only this checkout:
#   - every shell script here parses (`sh -n`);
#   - every Python file here compiles (`python3 -m py_compile`, its caches kept out of the checkout);
#   - the workflow, the builder Dockerfile and the runbook are the gate scaffold's (tests/test_gate.py).
# The SDK's Linux archives are not built here: that is a run of its own (sdk/README.md, "Building").
#
#   sh tools/check.sh
set -eu
cd "$(dirname "$0")/.."
fail=0
tmp=$(mktemp -d "${TMPDIR:-/tmp}/oocs-check.XXXXXX")
trap 'rm -rf "$tmp"' EXIT

git -c safe.directory='*' ls-files -z -- '*.sh' '*.py' | tr '\0' '\n' > "$tmp/files"
n=0
while IFS= read -r f; do
    n=$((n + 1))
    case $f in
        *.sh) sh -n "$f" || { echo "check: $f: does not parse"; fail=1; } ;;
        *.py) PYTHONPYCACHEPREFIX=$tmp/pycache python3 -m py_compile "$f" || { echo "check: $f: does not compile"; fail=1; } ;;
    esac
done < "$tmp/files"
echo "check: $n scripts read"

python3 -I tests/test_gate.py || { echo "check: tests/test_gate.py failed"; fail=1; }

[ "$fail" -eq 0 ] && echo "check: passed" || echo "check: FAILED"
exit "$fail"
