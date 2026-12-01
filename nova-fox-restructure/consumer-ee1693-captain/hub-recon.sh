#!/bin/bash
set +e
echo "=== CONSUMER EE1693 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=7a64ec35f50cedcd3a82d8d19df133babc748cfa"
echo "--- producer worktree ---"
cd ~/nf-build-ee1690 || exit 1
echo "branch=$(git branch --show-current) head=$(git rev-parse HEAD)"
git status --porcelain
echo "demo159_files=$(find builds/demo159 -type f | wc -l)"
echo "demo159_index_sha=$(sha256sum builds/demo159/index.html)"
echo "EXPECTED_DEMO159_INDEX_SHA=12bc44fe20cec0647004eccd0905191619b2ef1c3be700dba4a751fd3aabf594"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo159/index.html | sort | uniq -c
echo "--- delta footprint vs demo158 (briefed: world.js game3.js test3.mjs + built outputs index.html _built_module3.mjs lite.html) ---"
diff -rq builds/demo158 builds/demo159 2>&1 | head -30
echo "build3_page3_identical_check:"
cmp builds/demo158/build3.py builds/demo159/build3.py && echo "build3.py IDENTICAL"
cmp builds/demo158/page3.html builds/demo159/page3.html && echo "page3.html IDENTICAL"
echo "--- demo160 occupancy ---"
cd ~/nf-repo
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo160" ] && echo "demo160 in wt:$wt"; done
[ -d ~/nf-repo/builds/demo160 ] && echo "demo160 in nf-repo-builds"
[ -n "$(git ls-tree --name-only origin/exo builds/demo160)" ] && echo "demo160 in exo-tree"
ls ~/nf-repo/builds/ | tail -5
ls -d ~/nf-consumer-ee1693 ~/nf-ship-ee* 2>/dev/null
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
