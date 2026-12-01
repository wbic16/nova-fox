#!/bin/bash
# Runs ON awsbox: locate the phext.tech instance; compare SSO secret DIGESTS only.
set -u
echo "== phext-related user services =="
systemctl --user list-units --type=service --all 2>/dev/null | grep -i "phext\|edit" | head
echo "== home dirs that look like phext-edit instances =="
ls -d ~/phext* ~/edit* 2>/dev/null
echo "== wiki SSO secret length + digest (digest only, never the value) =="
PID=$(systemctl --user show -p MainPID --value nova-fox-wiki 2>/dev/null)
if [ -r /proc/$PID/environ ]; then
  V=$(tr '\0' '\n' < /proc/$PID/environ | sed -n 's/^PHEXT_SSO_SECRET=//p')
  echo "wiki PHEXT_SSO_SECRET len=${#V}"
  printf '%s' "$V" | sha256sum | sed 's/^/wiki PHEXT_SSO_SECRET sha256=/' | cut -c1-40
fi
echo "== candidate provider env files =="
for f in ~/phext-edit/oauth.env ~/phext.tech/oauth.env ~/phext-edit-prod/oauth.env; do
  [ -f "$f" ] && echo "found: $f"
done
