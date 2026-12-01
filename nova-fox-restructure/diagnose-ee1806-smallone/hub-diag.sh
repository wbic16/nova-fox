#!/bin/bash
set +e
echo "=== DIAGNOSE EE1806 SMALLONE ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "load=$(cat /proc/loadavg) nproc=$(nproc) uptime=$(uptime)"
echo "--- recon exo ---"
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED=482861d2995d2115c9d1b1755922049b24b0e065"
echo "REBASE_NEEDED_COUNT=$(grep -l REBASE-NEEDED *.md 2>/dev/null | wc -l)"
grep -rn REBASE-NEEDED *.md 2>/dev/null | head -20; echo "rebase_scan_done"
git log --oneline -3 origin/exo
echo "--- jenkins recon ---"
TOKEN=$( { cat /root/ldap-credentials.txt 2>/dev/null || sudo -n cat /root/ldap-credentials.txt 2>/dev/null; } | awk -F: '/^builders_api_token:/{v=$2; gsub(/^[ \t]+|[ \t]+$/,"",v); print v}' )
echo "TOKEN_LEN:${#TOKEN}"
BASE="http://100.88.154.1:8080/job/nova-fox-e2e"
curl -s -u "builders:$TOKEN" "$BASE/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('nextBuildNumber',d.get('nextBuildNumber'))"
curl -s -u "builders:$TOKEN" "$BASE/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('number'),d.get('result'),d.get('duration'),d.get('building'))"
for n in 158 159; do curl -s -u "builders:$TOKEN" "$BASE/$n/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('build',d.get('number'),d.get('result'),'durationMs',d.get('duration'),'timestamp',d.get('timestamp'))"; done
echo "--- locate trees ---"
ls -d ~/nf-build-ee1797/builds/demo179 ~/nf-build-ee1797/builds/demo178 2>/dev/null
ls -d ~/nf-consumer-ee1805/builds/demo180 2>/dev/null && echo "consumer180_present" || echo "consumer180_absent"
ls -d ~/nf-repo/builds/demo180 ~/nf-repo/builds/demo179 ~/nf-repo/builds/demo178 2>/dev/null; echo "nf-repo builds listed"
# materialize demo180 from nf-repo if consumer absent, into /tmp diag dir (not editing tree)
DIAG180=""
if [ -d ~/nf-consumer-ee1805/builds/demo180 ]; then DIAG180=~/nf-consumer-ee1805/builds/demo180; echo "DIAG180_SOURCE=consumer_worktree $DIAG180";
elif [ -d ~/nf-repo/builds/demo180 ]; then DIAG180=~/nf-repo/builds/demo180; echo "DIAG180_SOURCE=nf-repo $DIAG180";
else mkdir -p /tmp/diag-ee1806; git -C ~/nf-repo archive origin/exo builds/demo180 | tar -x -C /tmp/diag-ee1806; DIAG180=/tmp/diag-ee1806/builds/demo180; echo "DIAG180_SOURCE=git_archive $DIAG180"; fi
D179=~/nf-build-ee1797/builds/demo179
echo "D179=$D179 DIAG180=$DIAG180"
echo "--- sha256 key files ---"
for f in index.html game3.js world.js test3.mjs cdp_test3.mjs; do
  echo "file $f"
  sha256sum "$D179/$f" 2>&1
  sha256sum "$DIAG180/$f" 2>&1
done
echo "--- diff -rq demo179 vs demo180 excluding assets ---"
# exclude assets snapshot dirs: use rsync-like diff via find? Use diff -rq then filter assets/
diff -rq "$D179" "$DIAG180" 2>&1 | grep -v "/assets/" | head -100; echo "diff_filtered_exit_note done"
echo "--- diff -rq full count ---"
diff -rq "$D179" "$DIAG180" 2>&1 | wc -l
diff -rq "$D179" "$DIAG180" 2>&1 | head -100
echo "--- demo178 locate ---"
D178=""
for cand in ~/nf-ship-ee1792/builds/demo178 ~/nf-consumer-ee1791/builds/demo178 ~/nf-build-ee1797/builds/demo178 ~/nf-repo/builds/demo178; do if [ -d "$cand" ]; then D178="$cand"; echo "D178=$D178"; break; fi; done
if [ -z "$D178" ]; then mkdir -p /tmp/diag-ee1806-178; git -C ~/nf-repo archive e3e9c39227dff607d647d8ead59eddb3ef031f08 builds/demo178 2>/dev/null | tar -x -C /tmp/diag-ee1806-178; D178=/tmp/diag-ee1806-178/builds/demo178; echo "D178_archive=$D178 ls:"; ls "$D178" 2>&1 | head; fi
for f in index.html game3.js world.js test3.mjs cdp_test3.mjs; do echo "file178 $f"; sha256sum "$D178/$f" 2>&1; done
echo "--- delta demo178->demo179 files ---"
diff -rq "$D178" "$D179" 2>&1 | grep -v "/assets/" | head -50
echo "--- check anatomy: search cdp_test3.mjs in demo180 ---"
grep -n "landed hit sounds\|feedback #24\|contact noise" "$DIAG180/cdp_test3.mjs" | head -40
grep -n "landed hit sounds\|feedback #24\|contact noise" "$D179/cdp_test3.mjs" | head -40
# extract surrounding context: find line number then sed
LN=$(grep -n "landed hit sounds" "$DIAG180/cdp_test3.mjs" | head -1 | cut -d: -f1); echo "CHECK_LINE=$LN"
if [ -n "$LN" ]; then S=$((LN-120)); [ $S -lt 1 ] && S=1; E=$((LN+40)); sed -n "${S},${E}p" "$DIAG180/cdp_test3.mjs"; fi
echo "--- timing sensitivity grep around check ---"
if [ -n "$LN" ]; then S=$((LN-120)); [ $S -lt 1 ] && S=1; E=$((LN+40)); sed -n "${S},${E}p" "$DIAG180/cdp_test3.mjs" | grep -n "sleep\|setTimeout\|wait\|poll\|Date.now\|Math.random\|timeout\|retry" ; fi
grep -n "function sleep\|const sleep\|await sleep\|setTimeout" "$DIAG180/cdp_test3.mjs" | head -40
echo "--- sound path in game3/world ---"
grep -n "contact.*noise\|noise\|voice" "$DIAG180/game3.js" | head -80
grep -n "contact.*noise\|noise\|voice" "$DIAG180/world.js" | head -80
echo "--- diff demo178 vs demo179 game3/world for sound/voice/noise lines ---"
diff -u "$D178/game3.js" "$D179/game3.js" 2>&1 | grep -i -C3 "noise\|voice\|sound\|sfx\|audio" | head -120; echo "game3_sound_diff_done"
diff -u "$D178/world.js" "$D179/world.js" 2>&1 | grep -i -C3 "noise\|voice\|sound\|sfx\|audio" | head -120; echo "world_sound_diff_done"
echo "--- full diff stat 178->179 ---"
diff -u "$D178/game3.js" "$D179/game3.js" 2>&1 | head -200
echo "--- jenkins consoles ---"
ls -l /tmp/e2e-ee1805-console.txt 2>&1
for n in 158 159; do
  curl -s -u "builders:$TOKEN" "$BASE/$n/consoleText" -o "/tmp/diag-ee1806-console-$n.txt"; echo "console$n bytes=$(wc -c < /tmp/diag-ee1806-console-$n.txt) lines=$(wc -l < /tmp/diag-ee1806-console-$n.txt)"
  grep -n "E2E-SUMMARY\|FAIL \|landed hit" "/tmp/diag-ee1806-console-$n.txt" | head -60
  echo "--- console$n tail ---"; tail -30 "/tmp/diag-ee1806-console-$n.txt"
  echo "--- console$n around landed hit ---"; grep -n -C 15 "landed hit sounds" "/tmp/diag-ee1806-console-$n.txt" | head -80
  echo "--- console$n timeouts/errors ---"; grep -i -n "timeout\|timed out\|ECONN\|error" "/tmp/diag-ee1806-console-$n.txt" | head -40
done
echo "--- compare durations / counts ---"
grep -h "E2E-SUMMARY" /tmp/diag-ee1806-console-158.txt /tmp/diag-ee1806-console-159.txt
echo "=== DIAG DONE EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 )) load=$(cat /proc/loadavg) ==="
