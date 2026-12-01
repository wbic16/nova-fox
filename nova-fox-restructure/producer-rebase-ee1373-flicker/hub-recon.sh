#!/bin/bash
set +e
echo "=== PRODUCER REBASE EE1373 FLICKER RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "nfrepo_head=$(git rev-parse HEAD)"
echo "nfrepo_origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
echo "nfrepo_tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -10
echo "--- nf-flicker state ---"
git -C ~/nf-flicker branch --show-current
echo "flicker_head=$(git -C ~/nf-flicker rev-parse HEAD)"
echo "flicker_parent=$(git -C ~/nf-flicker rev-parse HEAD^)"
echo "flicker_dirty=$(git -C ~/nf-flicker status --porcelain | wc -l)"
git -C ~/nf-flicker status --porcelain | head -5
git worktree list
echo "--- tuning markers ---"
echo "flicker demo73 (should be TUNED, parent b6550d4 tree):"
grep -o "FAMILIAR_RANGE_CELLS = [0-9]*" ~/nf-flicker/builds/demo73/world.js | head -1
grep -c "PURSUIT_CAP_CELLS" ~/nf-flicker/builds/demo73/world.js
echo "flicker demo74 (should be UNTUNED + flicker):"
grep -o "FAMILIAR_RANGE_CELLS = [0-9]*" ~/nf-flicker/builds/demo74/world.js | head -1
grep -c "PURSUIT_CAP_CELLS" ~/nf-flicker/builds/demo74/world.js
grep -c "flickerRises" ~/nf-flicker/builds/demo74/world.js
echo "nfrepo demo73 (tuned, at exo head):"
grep -o "FAMILIAR_RANGE_CELLS = [0-9]*" ~/nf-repo/builds/demo73/world.js | head -1
echo "--- demo74 vs untuned demo73 (ebd9b62) file-level diff ---"
rm -rf /tmp/nf1373; mkdir -p /tmp/nf1373/base73
git archive ebd9b62870ca8fa9e9beb96afdc8ff7fee677707 builds/demo73 | tar -x -C /tmp/nf1373/base73 --strip-components=2
echo "archive_exit=$?"
diff -rq /tmp/nf1373/base73 ~/nf-flicker/builds/demo74 2>&1 | head -30
echo "--- demo74 vs tuned demo73 (in nf-flicker) file-level diff ---"
diff -rq ~/nf-flicker/builds/demo73 ~/nf-flicker/builds/demo74 2>&1 | head -30
echo "--- build3.py inspection (demo74) ---"
head -60 ~/nf-flicker/builds/demo74/build3.py
echo "--- sizes ---"
ls -la ~/nf-flicker/builds/demo74/index.html ~/nf-flicker/builds/demo74/_built_module3.mjs ~/nf-flicker/builds/demo73/index.html
grep -c "NF_SHIP_EE:" ~/nf-flicker/builds/demo74/index.html ~/nf-flicker/builds/demo74/game3.js
echo "narration_mentions_demo74_index=$(grep -c -i narration ~/nf-flicker/builds/demo74/index.html)"
echo "--- jenkins state ---"
TOKEN=<redacted>
if [ -z "${TOKEN:-}" ]; then TOKEN=<redacted> grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('nextBuildNumber',d.get('nextBuildNumber'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('number'),'building',d.get('building'),'result',d.get('result'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'),'totalExecutors',d.get('totalExecutors'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items',len(d.get('items',[])))"
echo "--- port 9542 ---"
ss -tlnp 2>/dev/null | grep ":9542" ; echo "port9542_grep_exit=$? (1 = free)"
echo "=== RECON DONE ==="
