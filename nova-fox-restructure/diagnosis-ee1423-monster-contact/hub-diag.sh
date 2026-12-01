#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== HEAD ==="
git log --oneline -3
echo "=== console files present ==="
ls -la /tmp/e2e77-console.txt /tmp/e2e75-console.txt /tmp/nf1419-console.txt /tmp/e2e76-console.txt 2>&1
if [ ! -s /tmp/e2e77-console.txt ]; then
  TOKEN=$(grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
  if [ -z "$TOKEN" ]; then TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
  echo "TOKEN_LEN:${#TOKEN}"
  curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/77/consoleText" > /tmp/e2e77-console.txt
  echo "fetched77_lines:"; wc -l /tmp/e2e77-console.txt
fi
echo "=== #77 monster context (grep -n, with line numbers) ==="
grep -n -i "monster" /tmp/e2e77-console.txt | head -60
echo "=== #77 full console lines around FAIL (context via grep -B5 -A5) ==="
grep -n -B8 -A3 "monster contact" /tmp/e2e77-console.txt | head -120
echo "=== #77 ok/FAIL sequence near monster section: all lines containing ward ==="
grep -n -i "ward" /tmp/e2e77-console.txt | head -40
echo "=== #77 summary + duration ==="
grep -E "E2E-SUMMARY" /tmp/e2e77-console.txt
echo "=== #76 console monster lines (if present) ==="
for f in /tmp/nf1419-console.txt /tmp/e2e76-console.txt; do
  if [ -s "$f" ]; then echo "--- $f"; grep -n -i "monster contact\|E2E-SUMMARY" "$f" | head -20; fi
done
echo "=== #75 console monster lines (if present) ==="
if [ -s /tmp/e2e75-console.txt ]; then grep -n -i "monster contact\|E2E-SUMMARY" /tmp/e2e75-console.txt | head -20; fi
echo "=== Jenkins #75/#76/#77 api summaries via REST ==="
TOKEN=$(grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "$TOKEN" ]; then TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
echo "TOKEN_LEN:${#TOKEN}"
for bn in 75 76 77; do
  curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$bn/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('build',d.get('number'),'result',d.get('result'),'duration_ms',d.get('duration'))" 2>/dev/null || echo "build $bn api parse fail"
done
echo "=== check implementation: grep monster contact in demo82 cdp_test3.mjs ==="
grep -n "monster contact\|outside the ward\|monster contact drops" builds/demo82/cdp_test3.mjs | head -20
echo "=== code identity: sha256 demo81 vs demo82 game files ==="
for f in world.js game3.js economy.js forms.js ideas.js page3.html test3.mjs index.html; do
  a=$(sha256sum builds/demo81/$f 2>/dev/null | cut -d' ' -f1)
  b=$(sha256sum builds/demo82/$f 2>/dev/null | cut -d' ' -f1)
  if [ "$a" = "$b" ]; then echo "IDENTICAL $f $a"; else echo "DIFFER $f demo81=$a demo82=$b"; fi
done
echo "=== diff -rq demo81 demo82 ==="
diff -rq builds/demo81 builds/demo82 | head -40
echo "=== feature commit c8e7068 stat ==="
git show --stat --oneline c8e7068 | head -20
echo "DIAG_DONE"
