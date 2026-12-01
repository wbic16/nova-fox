#!/bin/bash
cd ~/nf-repo/builds/demo73
node test3.mjs > /tmp/demo73-unit.log 2>&1; echo "unit exit: $?"
grep -E "^FAIL" /tmp/demo73-unit.log | head -n 20
grep -E "MW-" /tmp/demo73-unit.log
tail -n 2 /tmp/demo73-unit.log
sha256sum assets/1319/music/manifest.json
cd ~/nf-repo && git status --porcelain | grep -v '^?? builds/demo28' | grep -v 'hub-verify' | head -n 40
git diff --stat HEAD -- builds/demo72 | tail -n 2; echo "demo72 diff lines above (must be empty)"
