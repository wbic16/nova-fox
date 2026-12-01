#!/bin/bash
set +e
cat /tmp/e2e130-console.txt
echo "=== END CONSOLE ==="
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | python3 -c "import sys; [print(l.split(':',1)[1].strip()) for l in sys.stdin if l.startswith('builders_api_token')]" | head -1)
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/130/api/json" | python3 -m json.tool | head -40
