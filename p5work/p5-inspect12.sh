#!/bin/bash
set -u
TOKEN=$(sudo grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt)
BASE="http://100.88.154.1:8080"
echo ---P2DIG-FULL-CONFIG---
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e-p2dig/config.xml"
echo
echo ---TOKEN-FILE---
ls -la /home/wbic16/msg-probe/ 2>/dev/null || echo "msg-probe dir absent"
echo ---PROBE-P2-HEAD---
sed -n '1,80p' ~/nf-env/areas/p2dig/engine/integration/probe-p2.mjs
