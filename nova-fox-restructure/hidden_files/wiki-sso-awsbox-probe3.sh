#!/bin/bash
# Runs ON awsbox: where do phext.tech / edit.phext.io terminate? (read-only)
set -u
echo "== nginx server blocks for phext.tech / edit.phext.io =="
sudo -n grep -rn "phext.tech\|edit.phext.io" /etc/nginx/ 2>/dev/null | grep -v "^Binary" | head -30 || grep -rn "phext.tech\|edit.phext.io" /etc/nginx/ 2>/dev/null | head -30
echo "== listening ports owned by wbic16 processes =="
ss -ltnp 2>/dev/null | head -25
echo "== phext-live.sh (launch script?) head =="
head -30 ~/phext-live.sh 2>/dev/null
