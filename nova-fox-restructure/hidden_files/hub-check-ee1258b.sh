#!/bin/bash
set +e
CUT='2026-11-28 08:26:00 UTC'
echo "=== 9b TMP ACTIVITY SINCE CUTOFF (follow-up, main run truncated after sec 8) ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW=$EE"
echo "load:"; cat /proc/loadavg; uptime
find /tmp -maxdepth 2 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "tmp_newer_done empty=zero"
echo "--- nf-e2e-38 e2e.log size/mtime ---"; stat -c '%s %y %n' /tmp/nf-e2e-38/e2e.log 2>&1; grep -c '^  ok' /tmp/nf-e2e-38/e2e.log 2>&1; grep -c '^FAIL' /tmp/nf-e2e-38/e2e.log 2>&1; tail -5 /tmp/nf-e2e-38/e2e.log 2>&1
echo "--- worktree files newer ---"
find ~/nf-a2-* ~/nf-repo -newermt "$CUT" -type f -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -60; echo "wt_newer_done empty=zero"
echo "load_end:"; cat /proc/loadavg
echo "=== DONE-B ==="
