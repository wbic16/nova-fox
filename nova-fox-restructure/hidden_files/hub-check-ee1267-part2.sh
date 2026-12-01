#!/bin/bash
set +e
CUT='2026-11-28 09:43:13 UTC'
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"
NOW=$(date +%s); echo "EE_NOW=$(( (NOW - 1795327200)/420 + 1 ))"
echo "--- live fv processes (full) ---"
ps aux 2>&1 | grep -E 'fv-run|fv-f[0-9]dbg|nf-fv-|nf-dbg' | grep -v grep | head -30; echo "ps_fv_done empty_above=no_live_fv"
echo "--- fv files newest 12 ---"; ls -lt --time-style=full-iso ~/fv-* 2>&1 | head -13
echo "--- tmp fv/dbg dirs newest 6 ---"; ls -ldt --time-style=full-iso /tmp/nf-fv-* /tmp/nf-dbg* 2>&1 | head -7
echo "--- verdict grep in ALL fv-* and any file newer than cutoff (home maxdepth2) ---"
grep -rn -E 'PASS ::|FAIL ::|RESULT F|ALL-PASS|FAILURES=' ~/fv-* 2>/dev/null | head -40; echo "fv_verdict_done empty_above=zero"
find ~ -maxdepth 2 -type f -newermt "$CUT" -not -path '*/.git/*' 2>/dev/null | xargs grep -l -E 'PASS ::|FAIL ::' 2>/dev/null | head; echo "home_verdict_newer_done empty_above=zero"
echo "--- fv-http.log tail 15 ---"; tail -15 ~/fv-http.log 2>&1
echo "--- fv-run.sh content ---"; cat ~/fv-run.sh 2>&1
cat /proc/loadavg
echo "=== DONE PART2 ==="
