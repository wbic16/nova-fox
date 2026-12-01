#!/bin/bash
set +e
cd ~/nf-harnessfix/builds/demo73 || exit 1
node --check cdp_test3.mjs && echo "SYNTAX_OK" || echo "SYNTAX_FAIL"
node test3.mjs > /tmp/nf1379-unit.log 2>&1; echo "unit_exit=$?"
tail -5 /tmp/nf1379-unit.log
grep -E "pass|fail" /tmp/nf1379-unit.log | tail -5
cd ~/nf-harnessfix || exit 1
git add builds/demo73/cdp_test3.mjs
git -c user.name="nova-fox producer" -c user.email="producer@phext.local" commit -m "demo73 harness EE 1379: touch crossing mirrors crossHomeToNova (diagnosis EE 1376 s6)

Touch preamble: teleport to Arrival meadow (8,8), settle, play 1-4-9,
walk with retry discipline (up to 3 attempts, ~30s per attempt, early
abort on dead fox or folded rift !rift && !transit after ~4s) instead
of the bare tune + walkThroughRift from an uncontrolled fox position.
Harness only: no game code, no check names/assertions changed." 2>&1 | tail -3
echo "COMMIT=$(git rev-parse HEAD)"
git log --oneline -2
git status --porcelain | head
git show --stat HEAD | tail -5
