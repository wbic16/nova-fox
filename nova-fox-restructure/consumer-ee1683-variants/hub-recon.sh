#!/bin/bash
set +e
echo "=== CONSUMER EE1683 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=e28448347aebe8a37f5e6b790ada04bc7ffe8dc4"
echo "--- producer worktree ---"
cd ~/nf-build-ee1679 || exit 1
echo "branch=$(git branch --show-current) head=$(git rev-parse HEAD)"
git status --porcelain
echo "demo157_files=$(find builds/demo157 -type f | wc -l)"
echo "demo157_index_sha=$(sha256sum builds/demo157/index.html)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo157/index.html | sort | uniq -c
echo "--- demo158 occupancy ---"
cd ~/nf-repo
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo158" ] && echo "demo158 in wt:$wt"; done
[ -d ~/nf-repo/builds/demo158 ] && echo "demo158 in nf-repo-builds"
[ -n "$(git ls-tree --name-only origin/exo builds/demo158)" ] && echo "demo158 in exo-tree"
ls ~/nf-repo/builds/ | tail -5
ls -d ~/nf-consumer-ee1683 ~/nf-ship-ee* 2>/dev/null
echo "--- variants archive ---"
ls ~/nf-variants/ | grep -E '^[0-9]+$' | sort -n | tr '\n' ' '; echo
python3 -c "import json; d=json.load(open('/home/wbic16/nf-variants/manifest.json')); print('manifest_pins', len(d['pins']), [p['ee'] for p in d['pins']])"
python3 -c "import json; d=json.load(open('/home/wbic16/nf-variants/fragments.json')); print('fragments_pins', len(d['pins']), [p['ee'] for p in d['pins']])"
echo "--- jenkins ---"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s\n' "$RAW" | grep '^builders_api_token:' | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '[:space:]')
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; print('nextBuildNumber',json.load(sys.stdin).get('nextBuildNumber'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('number'),d.get('result'),d.get('building'))"
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; break; fi; done
/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome --version 2>&1
echo "--- stress harness ---"; ls ~/nova-fox-mcp/stress-runs/ 2>/dev/null | tail -3
echo "--- wiki sync script ---"; ls -l ~/wikibox-repo/nova-fox/wiki-sync.py 2>&1
echo "--- copy-tree ---"; ls -l ~/nf-telemetry/copy-tree.sh 2>&1
echo "--- awsbox BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; ls ~/fox-phext-launch/site/variants/; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null; ls /sites/web/fox.phext.io/variants 2>/dev/null || echo NO_VARIANTS_WEBROOT' 2>&1 | grep -v cargo
echo "=== RECON DONE ==="
