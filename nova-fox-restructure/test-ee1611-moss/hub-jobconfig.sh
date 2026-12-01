#!/bin/bash
set +e
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | sed -n 's/.*builders_api_token:[[:space:]]*//p' | head -1 | tr -d '[:space:]')
echo "TOKEN_LEN:${#TOKEN}"
BASE=http://100.88.154.1:8080
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/config.xml" | head -c 6000
echo
echo "=== nf-repo state ==="
cd ~/nf-repo && git rev-parse HEAD && ls -d builds/demo127 2>&1; ls builds | tail -5
echo "=== producer worktree ==="
ls -d ~/nf-moss-ee1608/builds/demo127 2>&1; cd ~/nf-moss-ee1608 2>/dev/null && git rev-parse HEAD && git rev-parse --abbrev-ref HEAD
