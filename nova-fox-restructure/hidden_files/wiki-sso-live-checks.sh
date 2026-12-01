#!/bin/bash
# Runs ON the hub: live HTTP behavior of both instances, signed out.
set -u
unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY
echo "== 1. wiki /api/session =="
curl -s https://fox.phext.io/api/session; echo
echo "== 2. wiki local provider start (the dead end) =="
curl -s "https://fox.phext.io/api/auth/google?next=%2Fwiki%2F"; echo
echo "== 3. provider handoff start, signed out (headers only) =="
curl -s -o /dev/null -D - "https://phext.tech/api/auth/sso/novafoxwiki?return=/wiki/" | grep -i "^HTTP\|^location"
echo "== 4. wiki callback with a garbage assertion =="
curl -s -o /dev/null -w "callback status: %{http_code}\n" "https://fox.phext.io/api/auth/callback?assertion=AAAA.invalid"
echo "== 5. wiki reader page Sign in href =="
curl -s https://fox.phext.io/wiki/ | grep -o 'class="signin"[^>]*' | head -2
echo "== 6. unknown audience at provider (control: should 404) =="
curl -s -o /dev/null -w "evil-aud status: %{http_code}\n" "https://phext.tech/api/auth/sso/definitelynotaudience?return=/"
