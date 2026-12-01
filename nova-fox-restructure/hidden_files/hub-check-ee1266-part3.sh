#!/bin/bash
set +e
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"
ls -lt --time-style=full-iso ~/fv-* 2>&1 | head -30
echo "--- fv-run.sh ---"; cat ~/fv-run.sh 2>&1
echo "--- fv-http.log tail ---"; tail -30 ~/fv-http.log 2>&1
echo "--- grep PASS FAIL F-GAME in fv files and home logs newer ---"
grep -rn -iE 'F-GAME|PASS|FAIL' ~/fv-*.log ~/fv-*.txt ~/fv-*.out 2>/dev/null | head -80; echo "fv_log_grep_done"
ls -lt --time-style=full-iso ~/*.log ~/*.out 2>&1 | head -20
find ~ /tmp -maxdepth 2 -type f -newermt '2026-11-28 09:34:30 UTC' \( -iname '*fv*' -o -iname '*verif*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "fv_files_done"
echo "--- fv-run.mjs head 60 ---"; head -60 ~/fv-run.mjs 2>&1
echo "--- processes fv ---"; ps aux 2>&1 | grep -E 'fv-' | grep -v grep | head -10
cat /proc/loadavg
