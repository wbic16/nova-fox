#!/bin/bash
set +e
echo "=== CLOSE EE1479 READ-ONLY VERIFY - demo93 shipped EE1477 ==="
NOW=$(date +%s); echo "now=$(date -Is) unix=$NOW EE_NOW=$(( ( NOW - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || { echo "FAIL cd ~/nf-repo"; exit 1; }
echo "--- 1. git exo state ---"
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -3
git log -1 --format='head_subject=%s'
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "status_porcelain:"; git status --porcelain | head -30
[ "$(git rev-parse HEAD)" = "bbd9f323ef4240afae909982fa662651f3235e8e" ] && echo "HEAD_MATCHES_EXPECTED" || echo "HEAD_MISMATCH"
[ "$(git rev-parse origin/exo)" = "bbd9f323ef4240afae909982fa662651f3235e8e" ] && echo "ORIGIN_MATCHES_EXPECTED" || echo "ORIGIN_MISMATCH"
echo "--- 2. REBASE-NEEDED top-level *.md ---"
total=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); echo "$f: $c"; total=$((total + c)); done
echo "REBASE_NEEDED_TOTAL=$total"
echo "--- 3. builds/demo93/index.html ---"
sha256sum builds/demo93/index.html
echo "expected=bfaf6c0126859a1cb54ffa76ab6968b74b0cf65a4952a3e9732b362255658603"
echo "NF_SHIP_EE_1477_count=$(grep -o 'NF_SHIP_EE:1477' builds/demo93/index.html | wc -l)"
echo "all_NF_tokens:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo93/index.html | sort | uniq -c
echo "index_title:"; grep -o '<title>[^<]*</title>' builds/demo93/index.html | head -3
grep -o "Nova Fox (EE[0-9]*)" builds/demo93/index.html | head -3
echo "--- 4+5. awsbox staging + webroot via hub route (read-only) ---"
timeout 90 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' <<'AWS'
set +e
echo "awsbox_now=$(date -Is) unix=$(date +%s)"
echo "-- staging site/nova-fox-full.html --"
sha256sum ~/fox-phext-launch/site/nova-fox-full.html
echo "expected_full=bfaf6c0126859a1cb54ffa76ab6968b74b0cf65a4952a3e9732b362255658603"
echo "full_NF1477_count=$(grep -o NF_SHIP_EE:1477 ~/fox-phext-launch/site/nova-fox-full.html | wc -l)"
grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/nova-fox-full.html | sort | uniq -c
grep -o "Nova Fox (EE[0-9]*)" ~/fox-phext-launch/site/nova-fox-full.html | head -3
echo "-- staging site/index.html --"
sha256sum ~/fox-phext-launch/site/index.html
echo "expected_site_index=04c1281a64e7d7989ad0f4e1d098ee5aaa3554e5dbaf07f99065eb057ada73b6"
echo "site_index_NF1477_count=$(grep -o NF_SHIP_EE:1477 ~/fox-phext-launch/site/index.html | wc -l)"
grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c
grep -o "Nova Fox (EE[0-9]*)" ~/fox-phext-launch/site/index.html | head -3
echo "-- staging assets/1477 --"
ls -d ~/fox-phext-launch/site/assets/1477 2>&1; echo "assets1477_ls_exit=$?"
echo "assets1477_file_count=$(ls ~/fox-phext-launch/site/assets/1477 2>/dev/null | wc -l)"
ls ~/fox-phext-launch/site/assets/ | tail -8
echo "-- 5. webroot /sites/web/fox.phext.io/ --"
echo "webroot_index:"; sha256sum /sites/web/fox.phext.io/index.html
echo "webroot_index_NF_tokens:"; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html | sort | uniq -c
echo "webroot_full:"; sha256sum /sites/web/fox.phext.io/nova-fox-full.html 2>&1
echo "webroot_full_NF_tokens:"; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null | sort | uniq -c
ls -d /sites/web/fox.phext.io/assets/1477 2>&1; echo "webroot_assets1477_ls_exit=$?"
ls /sites/web/fox.phext.io/assets/ 2>/dev/null | tail -8
AWS
echo "aws_exit=$?"
echo "=== VERIFY DONE ==="
