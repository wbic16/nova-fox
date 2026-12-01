#!/bin/bash
set +e
echo "=== JENKINS 129 STATUS ==="
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | grep 'api_token' | head -1 | cut -d: -f2 | tr -d '[:space:]')
BN=$(cat /tmp/nf-ee1638-build.txt 2>/dev/null); echo "BUILD=$BN"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('building',d.get('building'),'result',d.get('result'),'duration_ms',d.get('duration'),'timestamp',d.get('timestamp'))"
echo "=== STATUS DONE ==="
