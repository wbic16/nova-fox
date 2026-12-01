#!/bin/bash
# Is the agent mint armed in production? A bogus secret distinguishes:
# 404 = unarmed (route does not exist), 401 = armed (uniform refusal).
set -u
unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY
echo "== bogus agent mint attempt =="
curl -s -o /tmp/mint-bogus.json -w "status: %{http_code}\n" -X POST "https://phext.tech/api/auth/sso/agent/assertion" \
  -H "x-phext-agent: emise" -H "x-phext-agent-secret: deliberately-bogus-probe" \
  -H "content-type: application/json" -d '{"aud":"novafoxwiki"}'
cat /tmp/mint-bogus.json; echo
echo "== hub qexo install dirs =="
ls -d ~/qexo* ~/apps/qexo* ~/.config/qexo* 2>/dev/null
find /home/wbic16 -maxdepth 2 -iname "*qexo*" 2>/dev/null | head
