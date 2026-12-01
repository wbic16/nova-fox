#!/bin/bash
set +e
echo "=== CLOSE EE1468 READ-ONLY VERIFY - THE STRATUM shipped EE1467 ==="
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
[ "$(git rev-parse HEAD)" = "8b141318e70ed36cd82b3763e3b708e862e7df91" ] && echo "HEAD_MATCHES_8b14131" || echo "HEAD_MISMATCH"
[ "$(git rev-parse origin/exo)" = "8b141318e70ed36cd82b3763e3b708e862e7df91" ] && echo "ORIGIN_MATCHES_8b14131" || echo "ORIGIN_MISMATCH"
echo "--- 2. REBASE-NEEDED top-level *.md ---"
total=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); echo "$f: $c"; total=$((total + c)); done
echo "REBASE_NEEDED_TOTAL=$total"
echo "--- 3. builds/demo92/index.html ---"
sha256sum builds/demo92/index.html
echo "expected=4c72a82de74d3efe4dfa55b335048089698e0242dde4363cbe8c427d68b8c4fa"
echo "NF_SHIP_EE_1467_count=$(grep -o 'NF_SHIP_EE:1467' builds/demo92/index.html | wc -l)"
echo "all_NF_tokens:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo92/index.html | sort | uniq -c
echo "index_title:"; grep -o '<title>[^<]*</title>' builds/demo92/index.html | head -3
grep -o "Nova Fox (EE[0-9]*)" builds/demo92/index.html | head -3
echo "page3_title:"; grep -o "Nova Fox (EE[0-9]*)" builds/demo92/page3.html 2>/dev/null | head -3
echo "--- 4+5. awsbox staging + webroot via hub route (read-only) ---"
timeout 90 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' <<'AWS'
set +e
echo "awsbox_now=$(date -Is) unix=$(date +%s)"
echo "-- staging site/index.html --"
sha256sum ~/fox-phext-launch/site/index.html
echo "expected_site_index=3933e21e8430659458db164005252b64ae6f0620b3a09ecb88b3bd071a74db75"
echo "site_index_NF1467_count=$(grep -o NF_SHIP_EE:1467 ~/fox-phext-launch/site/index.html | wc -l)"
grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c
echo "-- staging site/nova-fox-full.html --"
sha256sum ~/fox-phext-launch/site/nova-fox-full.html
echo "expected_full=4c72a82de74d3efe4dfa55b335048089698e0242dde4363cbe8c427d68b8c4fa"
echo "full_NF1467_count=$(grep -o NF_SHIP_EE:1467 ~/fox-phext-launch/site/nova-fox-full.html | wc -l)"
grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/nova-fox-full.html | sort | uniq -c
grep -o "Nova Fox (EE[0-9]*)" ~/fox-phext-launch/site/nova-fox-full.html | head -3
echo "-- staging assets/1467 --"
ls -d ~/fox-phext-launch/site/assets/1467 2>&1; echo "assets1467_ls_exit=$?"
echo "assets1467_file_count=$(ls ~/fox-phext-launch/site/assets/1467 2>/dev/null | wc -l)"
ls ~/fox-phext-launch/site/assets/ | tail -6
echo "-- 5. webroot /sites/web/fox.phext.io/ --"
sha256sum /sites/web/fox.phext.io/index.html
echo "expected_webroot_index=bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4"
echo "webroot_NF_tokens:"; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html | sort | uniq -c
ls -d /sites/web/fox.phext.io/assets/1467 2>&1; echo "webroot_assets1467_ls_exit=$?"
ls /sites/web/fox.phext.io/assets/ 2>/dev/null | tail -6
AWS
echo "aws_exit=$?"
echo "=== VERIFY DONE ==="
