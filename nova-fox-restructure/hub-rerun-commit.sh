#!/bin/bash
set -u
cd /home/wbic16/nf-repo/builds/demo20 || exit 99
echo "=== E2E with chromium-1248 ==="
ls /home/wbic16/.cache/ms-playwright/chromium-1248/chrome-linux64/chrome
/home/wbic16/.cache/ms-playwright/chromium-1248/chrome-linux64/chrome --version || true
NF_CHROME=/home/wbic16/.cache/ms-playwright/chromium-1248/chrome-linux64/chrome timeout 600 node cdp_test3.mjs > /tmp/demo20-e2e3.log 2>&1; echo "e2e1248 exit: $?"
grep -E "passed, .* failed" /tmp/demo20-e2e3.log || true
echo "--- FAIL names (truncated) ---"
grep "^FAIL" /tmp/demo20-e2e3.log | cut -c1-120 || echo "no FAIL"
echo "ok count:"; grep -c "^  ok" /tmp/demo20-e2e3.log || true
echo "=== FINAL VERIFY demo20 ==="
cd /home/wbic16/nf-repo
sha256sum builds/demo20/index.html builds/demo14/index.html
ls -l builds/demo20/index.html
grep -c "NF_SHIP_EE:950" builds/demo20/index.html
diff -rq builds/demo14 builds/demo20 || true
echo "=== GIT COMMIT demo20 ==="
git add builds/demo20
git status --porcelain -- builds/demo20 | head -n 60
git -c user.name="Emise" -c user.email="emise@phext.io" commit -m "demo20: hub-portable e2e harness (NF_CHROME/NF_URL/NF_PORT/NF_POLICY, port 9361, policy flags only when present) — copy of demo14, harness-only change" -- builds/demo20 || echo "commit failed/noop"
git log --oneline -3
git rev-parse HEAD
echo "=== PUSH ==="
git push origin exo 2>&1 | tail -n 20; echo "push exit: $?"
git status --porcelain | head -n 20
echo "=== DONE3 ==="
