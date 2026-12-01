#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== RECON ==="
date -Is; echo "HEAD=$(git rev-parse HEAD)"; echo "origin=$(git rev-parse origin/exo 2>/dev/null)"
git ls-remote origin exo 2>/dev/null | head -2
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -30
echo "REBASE_NEEDED_total_top_md:"; grep -r "REBASE-NEEDED" --include="*.md" . --max-count=100 2>/dev/null | grep -v "builds/" | wc -l; grep -l "REBASE-NEEDED" *.md 2>/dev/null; grep -c "REBASE-NEEDED" ~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md 2>/dev/null || echo "no local path hub"
# DEV-LOOP-LOG is not in nf-repo; check top-level md in repo
for f in *.md docs/*.md; do [ -f "$f" ] && echo "$f $(grep -c REBASE-NEEDED "$f")"; done
ls -d builds/demo96 builds/demo97 2>&1
sha256sum builds/demo96/index.html 2>&1
grep -o "NF_SHIP_EE:[0-9]*" builds/demo96/index.html | sort | uniq -c
echo "=== /tmp e2e99 saved console ==="
ls -l --time-style=full-iso /tmp/e2e99-console.txt /tmp/e2e98-console.txt 2>&1
wc -l /tmp/e2e99-console.txt 2>&1; md5sum /tmp/e2e99-console.txt 2>&1
echo "=== FETCH JENKINS 98/99 consoleText via builders token (token never printed) ==="
TOKEN=$(sed -n 's/^builders_api_token: *//p' /root/ldap-credentials.txt 2>/dev/null | head -1)
if [ -z "$TOKEN" ]; then TOKEN=$(sudo sed -n 's/^builders_api_token: *//p' /root/ldap-credentials.txt 2>/dev/null | head -1); fi
echo "token_len=${#TOKEN}"
BASE=http://100.88.154.1:8080
for BN in 98 99; do
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/consoleText" > /tmp/diag1502-$BN.txt 2>/dev/null
  echo "build $BN lines=$(wc -l < /tmp/diag1502-$BN.txt) bytes=$(wc -c < /tmp/diag1502-$BN.txt) md5=$(md5sum /tmp/diag1502-$BN.txt | cut -d' ' -f1)"
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print(' api',d.get('number'),d.get('result'),d.get('duration'),d.get('timestamp'))" 2>&1
done
echo "saved99_vs_fetched99:"; md5sum /tmp/e2e99-console.txt /tmp/diag1502-99.txt 2>&1; diff -q /tmp/e2e99-console.txt /tmp/diag1502-99.txt 2>&1
echo "=== DONE ==="
