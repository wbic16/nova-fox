#!/bin/bash
# Runs ON the hub: live verification of the deployed wiki SSO wiring, signed out.
set -u
unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY
W=https://fox.phext.io
echo "== 1. reader front page: sign-in href + content =="
curl -s $W/wiki/ > /tmp/w1.html
grep -o 'class="signin"[^>]*' /tmp/w1.html
grep -c "Nova Fox" /tmp/w1.html | sed 's/^/Nova Fox mentions: /'
echo "== 2. reader Feedback page renders + same door =="
curl -s "$W/wiki/?c=1.1.1/1.1.3/1.1.1" > /tmp/w2.html
grep -o 'class="signin"[^>]*' /tmp/w2.html
grep -o "<title>[^<]*" /tmp/w2.html
echo "== 3. editor shell at ?edit=1: SSO door present, dead links gone, shell intact =="
curl -s "$W/wiki/?edit=1" > /tmp/w3.html
grep -c "Sign in with phext.tech" /tmp/w3.html | sed 's/^/SSO anchors: /'
grep -c 'href="/api/auth/google?next=\|href="/api/auth/github?next=\|href="/api/auth/x?next=' /tmp/w3.html | sed 's/^/dead static hrefs: /'
grep -c "startWiki" /tmp/w3.html | sed 's/^/startWiki markers: /'
echo "== 4. session view unchanged =="
curl -s $W/api/session; echo
echo "== 5. private books posture =="
curl -s $W/api/phexts; echo
curl -s -o /dev/null -D - "$W/feedback/" | grep -i "^HTTP\|^location"
echo "== 6. callback rejects garbage =="
curl -s -o /dev/null -w "callback status: %{http_code}\n" "$W/api/auth/callback?assertion=AAAA.invalid"
echo "== 7. handoff start at provider, signed out =="
curl -s -o /dev/null -D - "https://phext.tech/api/auth/sso/novafoxwiki?return=/wiki/" | grep -i "^HTTP\|^location"
echo "== 8. provider sign-in surface loads (the bounce target) =="
curl -s -o /dev/null -w "edit.phext.io intro status: %{http_code}\n" "https://edit.phext.io/?next=%2Fapi%2Fauth%2Fsso%2Fnovafoxwiki%3Freturn%3D%252Fwiki%252F"
echo "== 9. heart image media route =="
curl -s -o /dev/null -w "media status: %{http_code}\n" "$W/api/wiki/media/9.9.9/9.9.9/1.1.1"
