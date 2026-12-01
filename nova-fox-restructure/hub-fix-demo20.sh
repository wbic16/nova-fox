#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== STATUS BEFORE RESTORE ==="
git status --porcelain -- builds/demo20 | head -n 100
echo "=== RESTORE index.html from demo14 ==="
cp -a builds/demo14/index.html builds/demo20/index.html
# build3.py may also have rewritten _built_module3.mjs or others; restore any demo20 file that differs from demo14 except cdp_test3.mjs
for f in builds/demo14/*; do
  base=$(basename "$f")
  if [ "$base" = "cdp_test3.mjs" ]; then continue; fi
  if [ -f "$f" ] && [ -f "builds/demo20/$base" ]; then
    if ! cmp -s "$f" "builds/demo20/$base"; then echo "DIFFERS: $base"; cp -a "$f" "builds/demo20/$base"; echo "restored $base"; fi
  fi
done
# recursive check for assets etc (top-level diff -r excluding cdp)
diff -rq builds/demo14 builds/demo20 || true
echo "=== VERIFY ==="
sha256sum builds/demo14/index.html builds/demo20/index.html
ls -l builds/demo20/index.html
grep -c "NF_SHIP_EE:950" builds/demo20/index.html
grep -n "idea" builds/demo20/cdp_test3.mjs | head -n 40
echo "idea check count in harness:"; grep -c "idea" builds/demo20/cdp_test3.mjs || true
cd /home/wbic16/nf-repo/builds/demo20 && node --check cdp_test3.mjs; echo "node-check exit: $?"
node test3.mjs > /tmp/demo20-unit2.log 2>&1; echo "unit exit: $?"; tail -n 3 /tmp/demo20-unit2.log
echo "=== E2E RERUN (correct index) ==="
CHROME_BIN=/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome
NF_CHROME="$CHROME_BIN" timeout 600 node cdp_test3.mjs > /tmp/demo20-e2e2.log 2>&1; echo "e2e exit: $?"
echo "--- summary ---"; tail -n 5 /tmp/demo20-e2e2.log
grep -E "passed, .* failed" /tmp/demo20-e2e2.log || true
echo "--- FAIL lines ---"; grep -n "^FAIL" /tmp/demo20-e2e2.log || echo "no FAIL lines"
echo "--- idea lines ---"; grep -n "idea" /tmp/demo20-e2e2.log || true
echo "ok count:"; grep -c "^  ok" /tmp/demo20-e2e2.log || true
wc -l /tmp/demo20-e2e2.log
echo "=== GIT TRACKING PATTERN ==="
cd /home/wbic16/nf-repo
git ls-files builds/demo19 | wc -l; git ls-files builds/demo20 | wc -l
git log --oneline -5 -- builds/demo19 | head
git status --porcelain -- builds/demo20 | head -n 80
echo "=== DONE2 ==="
