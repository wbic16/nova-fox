#!/bin/bash
set +e
echo "=== PRODUCER REBASE EE1373 PLACE + JENKINS PRECHECK START ==="
cd ~/nf-repo || exit 1
echo "nfrepo_head=$(git rev-parse HEAD) tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "existing demo74 placement (untracked): $(git status --porcelain -- builds/demo74 | head -2)"
rm -rf builds/demo74; echo "rm_exit=$?"
cp -a ~/nf-flicker/builds/demo74 builds/demo74; echo "cp_exit=$?"
echo "--- byte-identity: diff -r ---"
diff -r ~/nf-flicker/builds/demo74 builds/demo74 > /tmp/nf1373/place-diff.txt 2>&1; echo "diff_r_exit=$? lines=$(wc -l < /tmp/nf1373/place-diff.txt)"
echo "--- byte-identity: recursive sha256 aggregate ---"
A=$(cd ~/nf-flicker/builds/demo74 && find . -type f | sort | xargs sha256sum | sha256sum)
B=$(cd ~/nf-repo/builds/demo74 && find . -type f | sort | xargs sha256sum | sha256sum)
echo "flicker_agg=$A"
echo "nfrepo_agg=$B"
[ "$A" = "$B" ] && echo "AGGREGATE_MATCH" || echo "AGGREGATE_MISMATCH"
echo "filecount_flicker=$(find ~/nf-flicker/builds/demo74 -type f | wc -l) filecount_nfrepo=$(find ~/nf-repo/builds/demo74 -type f | wc -l)"
sha256sum ~/nf-repo/builds/demo74/world.js ~/nf-flicker/builds/demo74/world.js ~/nf-repo/builds/demo74/index.html ~/nf-flicker/builds/demo74/index.html
echo "nfrepo_tracked_dirty_after=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "--- jenkins precheck ---"
TK=$(sudo awk -F: '/^builders_api_token:/{gsub(/^[ \t]+/,"",$2); print $2}' /root/ldap-credentials.txt 2>/dev/null | head -1)
if [ -z "${TK:-}" ]; then TK=$(awk -F: '/^builders_api_token:/{gsub(/^[ \t]+/,"",$2); print $2}' /root/ldap-credentials.txt 2>/dev/null | head -1); fi
echo "TK_LEN:${#TK}"
curl -s -u "builders:$TK" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('nextBuildNumber',d.get('nextBuildNumber'))"
curl -s -u "builders:$TK" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('number'),'building',d.get('building'),'result',d.get('result'))"
curl -s -u "builders:$TK" "http://100.88.154.1:8080/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'),'totalExecutors',d.get('totalExecutors'))"
curl -s -u "builders:$TK" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); items=d.get('items',[]); print('queue_items',len(items)); [print(' queued:',i.get('task',{}).get('name'), i.get('params','')[:120]) for i in items]"
ss -tlnp 2>/dev/null | grep ":9542"; echo "port9542_grep_exit=$? (1 = free)"
echo "=== PLACE DONE ==="
