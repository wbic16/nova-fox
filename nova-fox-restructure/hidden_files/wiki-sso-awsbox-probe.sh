#!/bin/bash
# Runs ON awsbox: wiki instance config — names and secret LENGTHS only, never values.
set -u
echo "== instance dir =="
ls ~/nova-fox-wiki/ 2>/dev/null
echo "== bin =="
ls ~/nova-fox-wiki/bin/ 2>/dev/null
echo "== user unit =="
systemctl --user cat nova-fox-wiki 2>/dev/null | grep -v "^#" | head -40
echo "== service state =="
systemctl --user is-active nova-fox-wiki 2>/dev/null
echo "== env files present =="
ls -la ~/nova-fox-wiki/*.env ~/nova-fox-wiki/env* 2>/dev/null
echo "== effective env of the running process (names; secret lengths) =="
PID=$(systemctl --user show -p MainPID --value nova-fox-wiki 2>/dev/null)
echo "MainPID=$PID"
if [ -n "$PID" ] && [ "$PID" != "0" ] && [ -r /proc/$PID/environ ]; then
  tr '\0' '\n' < /proc/$PID/environ | while IFS='=' read -r k v; do
    case "$k" in
      *SECRET*|*KEY*|*TOKEN*) echo "$k = <redacted, len=${#v}>" ;;
      PHEXT_*|GOOGLE_*|GITHUB_*|X_*) echo "$k = $v" ;;
    esac
  done | sort
else
  echo "cannot read environ"
fi
