#!/bin/bash
set +e
CUT='2026-11-28 09:50:42 UTC'
echo "=== PART2 START ==="
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
NOW=$(date +%s); echo "EE_NOW=$(( (NOW - 1795327200)/420 + 1 )) now_unix=$NOW"
echo "load_start:"; cat /proc/loadavg
echo "=== 8B FIXTURE LEG ==="
echo "--- live fv processes ---"; ps aux 2>&1 | grep -E 'fv-run|fv-f[0-9]dbg|fv-recon|nf-fv-|nf-dbg' | grep -v grep | head -30; echo "ps_fv_done empty=no_live_fv"
echo "--- fv files newest 20 ---"; ls -lt --time-style=full-iso ~/fv-* 2>&1 | head -21
echo "--- fv-run.mjs stat + newer check ---"; stat -c '%s %y %n' ~/fv-run.mjs ~/fv-run.sh ~/fv-f4dbg.mjs ~/fv-recon10.sh ~/fv-http.log 2>&1; find ~/fv-run.mjs -newermt "$CUT" 2>/dev/null; echo "fv_mjs_newer_done empty=not_edited_since_cutoff"
echo "--- tmp fv/dbg dirs newest 8 ---"; ls -ldt --time-style=full-iso /tmp/nf-fv-* /tmp/nf-dbg* 2>&1 | head -9
echo "--- verdict grep ALL fv-* ---"; grep -rn -E 'PASS ::|FAIL ::|RESULT|ALL-PASS|FAILURES=' ~/fv-* 2>/dev/null | head -60; echo "fv_verdict_done empty=zero"
echo "--- verdict files newer home maxdepth2 ---"; find ~ -maxdepth 2 -type f -newermt "$CUT" -not -path '*/.git/*' 2>/dev/null | xargs grep -l -E 'PASS ::|FAIL ::|RESULT|F-GAME' 2>/dev/null | head; echo "home_verdict_newer_done empty=zero"
echo "--- fv-http.log tail 15 ---"; tail -15 ~/fv-http.log 2>&1
echo "--- home files newer than cutoff maxdepth2 ---"; find ~ -maxdepth 2 -type f -newermt "$CUT" -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -60; echo "home_newer_done"
echo "=== 9 GROK PACKET 4 ==="
grep -rln "Packet 4" /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox 2>/dev/null | head -20; echo "packet4_grep_done empty=zero"
for d in /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox; do echo "DIR $d:"; ls -lt --time-style=full-iso "$d" 2>&1 | head -7; echo "newer:"; find "$d" -maxdepth 1 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "newer_done_$d empty=zero"; done
echo "=== 10 AWSBOX VIA HUB ==="
timeout 25 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo AWS_OK $(hostname); sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c' 2>&1 | head -20
echo "awsbox_done prior sha=9c9a99379c0952be0c08edbe3557282600a69316ebd5dfb3d0f4f1eb13731a4e token=NF_SHIP_EE:1207"
echo "=== 11 JENKINS 40 RECHECK + EXO RECHECK ==="
cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber 2>&1; ls /var/lib/jenkins/jobs/nova-fox-e2e/builds 2>&1 | sort -n | tail -5; if [ -d /var/lib/jenkins/jobs/nova-fox-e2e/builds/40 ]; then echo BUILD40_EXISTS; grep -oE '<(building|result)>[^<]*</[^>]+>' /var/lib/jenkins/jobs/nova-fox-e2e/builds/40/build.xml 2>&1 | head; else echo BUILD40_ABSENT; fi
git -C ~/nf-repo ls-remote origin exo 2>&1; git -C ~/nf-repo rev-parse HEAD 2>&1
echo "=== FINAL ==="
NOW2=$(date +%s); echo "EE_NOW_END=$(( (NOW2 - 1795327200)/420 + 1 )) now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"; cat /proc/loadavg
echo "=== DONE PART2 ==="
