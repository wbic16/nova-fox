#!/bin/bash
set -u
TOKEN=$(grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null || sudo grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null)
BASE="http://100.88.154.1:8080"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/config.xml" > /tmp/nf-e2e-config.xml
echo "bytes=$(stat -c %s /tmp/nf-e2e-config.xml)"
python3 - <<'PY'
import re
x=open('/tmp/nf-e2e-config.xml').read()
# unescape script
import html
m=re.search(r'<script>(.*?)</script>', x, re.S)
if m: print(html.unescape(m.group(1)))
else: print(x[:8000])
PY
echo "=== nf-repo builds demo67? ==="
ls -d /home/wbic16/nf-repo/builds/demo67 2>&1; ls /home/wbic16/nf-repo/builds/ | tail -20
echo "=== nf-item6 location relative ==="
ls -d /home/wbic16/nf-item6/builds/demo67; cat /home/wbic16/nf-item6/.git 2>/dev/null | head -2
