#!/bin/bash
set -u
echo "=== TIME ==="; date -Is; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"; uptime
cd /home/wbic16/nf-repo && git fetch origin exo 2>&1; echo "fetch_exit=$?"; echo "origin_exo=$(git rev-parse origin/exo)"
echo "=== demo66 tree (nf-ship66) ==="
ls /home/wbic16/nf-ship66/builds/demo66 | head -50
ls /home/wbic16/nf-ship66/builds/demo66/assets 2>/dev/null
grep -n "NF_SHIP_EE" /home/wbic16/nf-ship66/builds/demo66/game3.js | head -5
grep -n "lite\|assets" /home/wbic16/nf-ship66/builds/demo66/build3.py | head -40
echo "=== demo67 delta files in nf-item6 ==="
cd /home/wbic16/nf-item6 && git status --porcelain=v1 -b | head; git log --oneline -2
for f in world.js game3.js test3.mjs; do echo "--- $f"; sha256sum builds/demo67/$f /home/wbic16/nf-ship66/builds/demo66/$f; done
echo "=== free trees ==="; ls /home/wbic16/nf-repo/builds/ | tail -8; ls -d /home/wbic16/nf-consumer-item6 2>/dev/null || echo "nf-consumer-item6 absent"
echo "=== jenkins queue ==="
TOKEN=$(grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); if [ -z "${TOKEN:-}" ]; then TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi; echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no)"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json?tree=items[task[name]]" | head -c 500; echo
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json?tree=lastBuild[number,result,building]" ; echo
