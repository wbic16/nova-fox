#!/bin/bash
set +e
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "=== 1 HUB STATE ==="
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "head=$(git rev-parse HEAD)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "untracked_count=$(git status --porcelain | grep -c '^??')"
git log --oneline -3
echo "--- builds list tail ---"
ls -d builds/demo* 2>/dev/null | sort -V | tail -5
echo "demo81_exists=$(test -d builds/demo81 && echo yes || echo no)"
ls builds/demo81/ 2>/dev/null | head -40

F=builds/demo81/cdp_test3.mjs
echo "=== 7 FILE META ==="
echo "file=$F"
wc -l "$F"
sha256sum "$F"
wc -c "$F"

echo "=== 2 crossHomeToNova LOCATE ==="
grep -n "crossHomeToNova" "$F"
echo "--- function definition context with line numbers ---"
# find def line
DEF=$(grep -n "crossHomeToNova" "$F" | head -1 | cut -d: -f1)
echo "first_match_line=$DEF"
# print 10 lines before def through 120 lines after, numbered
START=$((DEF-5)); if [ $START -lt 1 ]; then START=1; fi
END=$((DEF+120))
sed -n "${START},${END}p" "$F" | cat -n | sed "s/^/REL /"
echo "--- numbered absolute for def region ---"
awk -v s=$START -v e=$END 'NR>=s && NR<=e {printf "%d: %s\n", NR, $0}' "$F"

echo "=== 2b ALL CALL SITES CONTEXT ==="
grep -n "crossHomeToNova" "$F" | while IFS=: read -r ln rest; do
  echo "--- callsite line $ln: $rest ---"
  S=$((ln-12)); if [ $S -lt 1 ]; then S=1; fi
  E=$((ln+6))
  awk -v s=$S -v e=$E 'NR>=s && NR<=e {printf "%d: %s\n", NR, $0}' "$F"
done

echo "=== 3 touchSnap LOCATE ==="
grep -n "touchSnap\|touch.*[Ss]nap\|Snap" "$F" | head -80
echo "--- grep touch (case-insens) line numbers ---"
grep -ni "touch" "$F" | head -100

echo "=== 3b touchSnap region verbatim ==="
# For each touchSnap occurrence print context
grep -n "touchSnap" "$F" | cut -d: -f1 | while read -r ln; do
  echo "--- touchSnap at $ln context ---"
  S=$((ln-15)); if [ $S -lt 1 ]; then S=1; fi
  E=$((ln+15))
  awk -v s=$S -v e=$E 'NR>=s && NR<=e {printf "%d: %s\n", NR, $0}' "$F"
done

echo "=== 4 STATE HELPERS ==="
grep -n "function.*[Ss]tate\|const.*=.*async.*state\|getState\|snapshot\|evaluate\|Runtime.evaluate\|window\.__\|__state\|gameState\|state()" "$F" | head -100
echo "--- all helper function definitions ---"
grep -n "^function \|^async function \|^const [A-Za-z_]* = async\|^const [A-Za-z_]* = function\|^  function \|async function" "$F" | head -120
echo "--- evaluate helper definition search ---"
grep -n "evaluate" "$F" | head -60

echo "=== 4b FIELD EVIDENCE ==="
for field in realm yaw pitch gravDir dead transit rift heightAt "pos\.x" "pos\.y" "pos\.z" player pos vel onGround folded armed; do
  echo "--- field: $field ---"
  grep -n "$field" "$F" | head -20
done

echo "=== 4c state snapshot object literals ==="
grep -n "realm:" "$F" | head -40
grep -n "return {" "$F" | head -40

echo "=== 5 LOGGING CONVENTIONS ==="
grep -n "console\.log" "$F" | head -120
echo "--- log helper definitions ---"
grep -n "function log\|const log\|let log\|=>.*console" "$F" | head -20
echo "--- check/assert machinery ---"
grep -n "function check\|function ok\|function assert\|passed++\|failed++\|let passed\|let failed\|checks" "$F" | head -60
echo "--- console output parsing / page console errors ---"
grep -n "console.*error\|page.*console\|Console\|Runtime.console\|Log\." "$F" | head -40

echo "=== 5b first 120 lines (harness preamble) ==="
awk 'NR>=1 && NR<=120 {printf "%d: %s\n", NR, $0}' "$F"

echo "=== 6 UNIT PINS test3.mjs ==="
ls -l builds/demo81/test3.mjs builds/demo81/cdp_test3.mjs 2>&1
wc -l builds/demo81/test3.mjs
sha256sum builds/demo81/test3.mjs
grep -n "cdp_test3" builds/demo81/test3.mjs | head -40
echo "grep_cdp_exit=$?"
grep -n "crossHome\|touchSnap" builds/demo81/test3.mjs | head -40
echo "--- does test3 read any source files? readFileSync patterns ---"
grep -n "readFileSync\|readFile" builds/demo81/test3.mjs | head -60

echo "=== 2c crossHome exact boundaries via awk brace count hint ==="
grep -n "^}" "$F" | head -40
echo "=== DONE ==="
