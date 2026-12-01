#!/bin/bash
# Find where Emise's SSO agent credential lives on the hub (paths only, no values).
set -u
echo "== dirs of interest =="
ls -d ~/qexo-sso ~/workspace/qexo-sso ~/.config/qexo 2>/dev/null
echo "== files mentioning the agent mint headers (paths only) =="
grep -rl "x-phext-agent" ~/qexo-sso ~/workspace/qexo-sso ~/.config 2>/dev/null | head
echo "== files mentioning AGENT_EMISE or agent secret env names (paths only) =="
grep -rl "AGENT_EMISE\|SSO_AGENT_SECRET\|agent_secret" ~/qexo-sso ~/workspace/qexo-sso ~/.config ~/chat-mailbox 2>/dev/null | head
echo "== qexo-sso dir listing =="
ls -la ~/workspace/qexo-sso 2>/dev/null | head -20
ls -la ~/qexo-sso 2>/dev/null | head -20
