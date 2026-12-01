#!/bin/bash
# Runs ON awsbox: provider unit details + ravel consumer secret digest.
set -u
echo "== phext-edit.service unit =="
systemctl cat phext-edit.service 2>/dev/null | grep -v "^#" | head -30
echo "== provider process =="
PID=$(systemctl show -p MainPID --value phext-edit.service 2>/dev/null)
echo "MainPID=$PID user=$(ps -o user= -p "$PID" 2>/dev/null)"
if [ -r /proc/$PID/environ ]; then
  echo "environ readable"
  tr '\0' '\n' < /proc/$PID/environ | while IFS='=' read -r k v; do
    case "$k" in
      PHEXT_SSO_NOVAFOXWIKI_URL) echo "$k = $v" ;;
      PHEXT_SSO_SECRET) printf '%s' "$v" | sha256sum | cut -c1-16 | sed 's/^/provider PHEXT_SSO_SECRET sha256[:16]=/' ;;
      PHEXT_SSO_*) echo "$k = <set, len=${#v}>" ;;
    esac
  done
else
  echo "environ NOT readable (different uid / permissions)"
fi
echo "== ravel consumer sso.env digest =="
if grep -q "SSO_SECRET" /home/wbic16/ravel-serve/sso.env 2>/dev/null; then
  V=$(sed -n 's/^.*SSO_SECRET=//p' /home/wbic16/ravel-serve/sso.env | head -1)
  echo "ravel secret len=${#V}"
  printf '%s' "$V" | sha256sum | cut -c1-16 | sed 's/^/ravel SSO_SECRET sha256[:16]=/'
  grep -o "^[A-Z_]*SSO[A-Z_]*" /home/wbic16/ravel-serve/sso.env | sort -u
fi
