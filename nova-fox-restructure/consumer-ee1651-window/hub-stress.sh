#!/bin/bash
set +e
echo "=== CONSUMER EE1651 STRESS RUNG 4 ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nova-fox-mcp || exit 1
echo "harness_head=$(git rev-parse HEAD 2>/dev/null) harness_status=$(git status --porcelain 2>/dev/null | wc -l)"
ls stress-runs/ | tail -5
run_rung() {
  TAG=$1; DIR=$2
  echo "--- STRESS RUN $TAG buildDir=$DIR ---"
  echo "run_start=$(date -Is) EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
  node stress-run.mjs --k 4 --buildDir "$DIR" > /tmp/c1651-stress-$TAG.log 2>&1; echo "stress_${TAG}_exit=$?"
  tail -15 /tmp/c1651-stress-$TAG.log
  EE_DIR=$(ls -td stress-runs/ee*-k4 2>/dev/null | head -1)
  echo "summary_dir=$EE_DIR"
  cat "$EE_DIR/summary.json" 2>/dev/null | python3 -m json.tool 2>/dev/null | head -60
  cp "$EE_DIR/summary.json" /tmp/c1651-stress-summary-$TAG.json 2>/dev/null; echo "summary_copied_$TAG=$?"
  echo "run_end=$(date -Is)"
}
run_rung demo148 ~/nf-ship-ee1648/builds/demo148
run_rung demo153 ~/nf-consumer-ee1651/builds/demo153
echo "=== STRESS DONE ==="
