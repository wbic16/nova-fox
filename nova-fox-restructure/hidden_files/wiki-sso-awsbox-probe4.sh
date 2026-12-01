#!/bin/bash
# Runs ON awsbox: locate the provider (phext.tech) SSO config.
# Prints the NOVAFOXWIKI_URL value (a URL, not a secret) and the SSO secret DIGEST only.
set -u
echo "== env files mentioning NOVAFOXWIKI =="
grep -rl "PHEXT_SSO_NOVAFOXWIKI_URL" /home/wbic16 --include="*.env" --include="*.sh" --include="*.service" 2>/dev/null | head
echo "== search common instance dirs for oauth.env =="
find /home/wbic16 -maxdepth 3 -name "oauth.env" 2>/dev/null | head
for f in $(find /home/wbic16 -maxdepth 3 -name "oauth.env" 2>/dev/null | head -6); do
  echo "--- $f"
  grep -o "^PHEXT_SSO_NOVAFOXWIKI_URL=.*" "$f" 2>/dev/null || echo "  (no novafoxwiki url line)"
  if grep -q "^PHEXT_SSO_SECRET=" "$f" 2>/dev/null; then
    V=$(sed -n 's/^PHEXT_SSO_SECRET=//p' "$f" | head -1)
    echo "  PHEXT_SSO_SECRET len=${#V}"
    printf '%s' "$V" | sha256sum | cut -c1-16 | sed 's/^/  PHEXT_SSO_SECRET sha256[:16]=/'
  else
    echo "  (no PHEXT_SSO_SECRET line)"
  fi
done
