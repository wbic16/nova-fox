#!/bin/bash
set +e
echo "=== CONSUMER EE1657 STRESS demo156 rung 4 ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nova-fox-mcp || exit 1
ls stress-runs/ | tail -5
node stress-run.mjs --k 4 --buildDir ~/nf-consumer-ee1661/builds/demo156 > /tmp/c1661-stress-demo156.log 2>&1; echo "stress_exit=$?"
tail -5 /tmp/c1661-stress-demo156.log
EE_DIR=$(ls -td stress-runs/ee*-k4 | head -1); echo "summary_dir=$EE_DIR"
ls -la "$EE_DIR"
cp "$EE_DIR/summary.json" /tmp/c1661-stress-summary-demo156.json; echo "copied=$?"
python3 -c "
import json
d=json.load(open('/tmp/c1661-stress-summary-demo156.json'))
for k in ['run','k','buildDir','durationSec','wallMs','joinSuccess','breaks','verdict']:
    print(k,'=',d.get(k))
print('visibility=',d.get('visibilityAtSettle') or d.get('visibility'))
print('latency=',d.get('stateLatencyMs') or d.get('pooledStateLatencyMs') or d.get('latency'))
print('errors=',d.get('totalErrors'),'wedges=',d.get('totalWedges'),'deaths=',d.get('deaths'))
print('gwErrors=',d.get('gatewayErrors') or d.get('gateway'))
print('perPlayer=',[(p['player'],p['joinOk'],p['joinMs'],p['maxRemotesSeen'],p['errors'],p['wedges']) for p in d.get('perPlayer',[])])
print('all_keys=',sorted(d.keys()))
"
echo "=== STRESS DONE ==="
