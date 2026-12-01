#!/bin/bash
set +e
CUT='2026-11-28 09:34:30 UTC'
echo "=== 11 A2B4 / NEWER THAN CUTOFF (PART2) ==="
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"
stat -c '%s %y %n' ~/fv-run.mjs 2>&1; grep -n 'F-GAME' ~/fv-run.mjs 2>&1 | head -20; echo "fv_run_grep_done"
find ~ -maxdepth 3 -type f -newermt "$CUT" -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "home_newer_done empty_above=zero"
find ~ /tmp -type f -newermt "$CUT" \( -iname 'a2b4-*' -o -iname '*consumer-resume*' \) -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "a2b4_resume_newer_done empty_above=zero"
find /tmp -maxdepth 2 -type f -newermt "$CUT" -not -path '*GPUCache*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "tmp_newer_done empty_above=zero"
find ~/nf-a2-* ~/nf-repo -type f -newermt "$CUT" -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "wt_newer_done empty_above=zero"
echo "=== 13 GROK RETURN / EXTRA ==="
find ~ /tmp -type f -newermt "$CUT" -not -path "*/.git/*" 2>/dev/null | head -500 | xargs grep -l -iE "nf-probe|Packet 4" 2>/dev/null | head -40; echo "probe_newer_grep_done empty=zero"
ps aux 2>&1 | grep -iE 'fixture|F-GAME|packet|investigat|coordinat' | grep -v grep | head -20; echo "ps_extra_done"
ps aux 2>&1 | grep -iE 'cdp_test3|fv-run|chrome.*9516' | grep -v grep | head -5; echo "ps_fv_done"
echo "=== 12 LOAD END ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2"
cat /proc/loadavg
echo "=== DONE PART2 ==="
