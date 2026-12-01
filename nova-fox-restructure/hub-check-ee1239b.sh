#!/bin/bash
# READ-ONLY supplement EE 1239: sections 4b + 9 (awsbox ssh in main script consumed stdin)
set -u
echo "=== 4b. INVESTIGATOR / RIFT ACTIVITY since 2026-11-28 00:07 CST (=06:07 UTC) ==="
hostname; date -Is; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
ps -eo pid,etime,lstart,cmd 2>/dev/null | grep -Ei 'investigat|rift|probe|demo69|demo68|test3|cdp' | grep -v grep | grep -v 'chrome.*--type=' | head -40; echo "ps_investigator_done"
echo "-- /tmp files newer than 2026-11-28 06:07 UTC with rift/investigat/probe/demo69/demo68 in name --"
find /tmp -type f -newermt '2026-11-28 06:07:00 UTC' \( -iname '*rift*' -o -iname '*investigat*' -o -iname '*probe*' -o -iname '*demo69*' -o -iname '*demo68*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -80; echo "tmp_rift_find_done"
echo "-- ALL /tmp files newer than 2026-11-28 06:07 UTC count + non-chrome-profile sample --"
echo "tmp_all_newer_count=$(find /tmp -type f -newermt '2026-11-28 06:07:00 UTC' 2>/dev/null | wc -l)"
find /tmp -maxdepth 1 -type f -newermt '2026-11-28 06:07:00 UTC' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -80; echo "tmp_top_newer_done"
find /tmp -maxdepth 2 -type d -newermt '2026-11-28 06:07:00 UTC' -printf '%TY-%Tm-%Td %TH:%TM:%TS %p\n' 2>/dev/null | sort | head -40; echo "tmp_dirs_newer_done"
echo "-- consumer/repo files newer than 2026-11-28 06:07 UTC --"
find /home/wbic16/nf-a2-consumer /home/wbic16/nf-repo -type f -newermt '2026-11-28 06:07:00 UTC' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -80; echo "worktree_newer_done"
echo "=== 9. LOAD ==="; cat /proc/loadavg; uptime
echo "=== DONE-SUPPLEMENT ==="
