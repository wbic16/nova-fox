#!/bin/bash
# Trace the signed-out walk chain from the wiki's Sign in href to the final surface.
set -u
unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY
echo "== redirect chain from the handoff start =="
curl -s -o /tmp/final.html -w "final: %{http_code} %{url_effective}\n" -L --max-redirs 8 \
  "https://phext.tech/api/auth/sso/novafoxwiki?return=/wiki/"
echo "== hops =="
curl -s -o /dev/null -D - "https://edit.phext.io/?next=%2Fapi%2Fauth%2Fsso%2Fnovafoxwiki%3Freturn%3D%252Fwiki%252F" | grep -i "^HTTP\|^location"
echo "== final surface: provider sign-in anchors present? =="
grep -o 'data-provider="[a-z]*"' /tmp/final.html | sort -u
grep -c "Sign in with" /tmp/final.html | sed 's/^/Sign in with mentions: /'
grep -o "<title>[^<]*" /tmp/final.html | head -1
