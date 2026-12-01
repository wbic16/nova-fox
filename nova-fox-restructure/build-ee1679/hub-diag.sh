#!/bin/bash
set -u
echo "== unit log summary =="
grep -c '  ok  ' /tmp/b1679-unit.log || true
grep -c '  FAIL\|not ok' /tmp/b1679-unit.log || true
head -20 /tmp/b1679-unit.log
grep -n 'assets/1665' /tmp/b1679-unit.log | head -5
echo "== demo157 assets/1665 =="; find ~/nf-build-ee1679/builds/demo157/assets/1665 -maxdepth 2 | head -20
echo "== demo156 assets/1665 =="; find ~/nf-ship-ee1665/builds/demo156/assets/1665 -maxdepth 1 | head -20
echo "== who reads assets/<EE>/manifest.json in test3 =="
grep -n 'assets.*manifest' ~/nf-build-ee1679/builds/demo157/test3.mjs | head
echo "== is lite.html / assets snapshot tracked in demo156? =="
git -C ~/nf-ship-ee1665 ls-files builds/demo156 | grep -E 'lite|assets/1665' | head
git -C ~/nf-ship-ee1665 check-ignore -v builds/demo156/assets/1665/manifest.json builds/demo156/lite.html 2>/dev/null || echo "not ignored"
