#!/bin/bash
set +e
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
python3 -c "
import json
d=json.load(open('/tmp/c1657-stress-summary-demo154.json'))
print('hubLoadStart=',d.get('hubLoadStart'))
print('nodeLoadsAtEnd=',d.get('nodeLoadsAtEnd'))
print('hosting=',d.get('hosting'))
print('toolCalls=',d.get('toolCalls'),'wedgeRate=',d.get('wedgeRate'))
"
echo "load_now=$(cat /proc/loadavg)"
echo "--- top cpu processes now ---"
ps aux --sort=-%cpu | head -12
echo "=== DONE ==="
