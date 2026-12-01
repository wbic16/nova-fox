#!/bin/bash
set +e
echo "=== CONSUMER EE1651 STRESS RERUN demo153 (fresh EE run dir) ==="
# wait for a fresh EE so RUN_ID differs from ee1653-k4
CUR=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
echo "start_wait EE=$CUR at $(date -Is)"
while [ $(( ( $(date +%s) - 1795327200 ) / 420 + 1 )) -le 1653 ]; do sleep 15; done
echo "fresh EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 )) at $(date -Is)"
# ensure stray run-2 players (launched 00:50, 180s duration) are done
sleep 60
cd ~/nova-fox-mcp || exit 1
ls stress-runs/
echo "--- RUN demo153 k4 ---"
node stress-run.mjs --k 4 --buildDir ~/nf-consumer-ee1651/builds/demo153 > /tmp/c1651-stress-demo153-rerun.log 2>&1; echo "stress_exit=$?"
tail -5 /tmp/c1651-stress-demo153-rerun.log
EE_DIR=$(ls -td stress-runs/ee*-k4 | head -1); echo "summary_dir=$EE_DIR"
ls -la "$EE_DIR"
cp "$EE_DIR/summary.json" /tmp/c1651-stress-summary-demo153-rerun.json; echo "copied=$?"
echo "--- demo153 rerun summary key fields ---"
python3 -c "
import json
d=json.load(open('/tmp/c1651-stress-summary-demo153-rerun.json'))
for k in ['run','k','buildDir','durationSec','wallMs','joinSuccess','breaks','verdict']:
    print(k,'=',d.get(k))
print('visibility=',d.get('visibilityAtSettle') or d.get('visibility'))
print('latency=',d.get('stateLatencyMs') or d.get('pooledStateLatencyMs') or d.get('latency'))
print('errors=',d.get('totalErrors'),'wedges=',d.get('totalWedges'),'deaths=',d.get('deaths'))
print('gwErrors=',d.get('gatewayErrors') or d.get('gateway'))
print('perPlayer=',[(p['player'],p['joinOk'],p['joinMs'],p['maxRemotesSeen'],p['errors'],p['wedges']) for p in d.get('perPlayer',[])])
print('all_keys=',sorted(d.keys()))
"
echo "--- demo148 summary key fields (from genuine run) ---"
python3 -c "
import json
d=json.load(open('/tmp/c1651-stress-summary-demo148.json'))
for k in ['run','k','buildDir','durationSec','wallMs','joinSuccess','breaks','verdict']:
    print(k,'=',d.get(k))
print('perPlayer=',[(p['player'],p['joinOk'],p['joinMs'],p['maxRemotesSeen'],p['errors'],p['wedges']) for p in d.get('perPlayer',[])])
print('all_keys=',sorted(d.keys()))
"
echo "=== STRESS RERUN DONE ==="
