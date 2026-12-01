#!/bin/bash
# Read the fragment router JS from the live shell. Runs ON the hub.
set -u
P=https://fox.phext.io
echo "== shell at /wiki/?sent=1 (what the door redirect serves) =="
curl -s "$P/wiki/?sent=1" -o /tmp/shell-sent.html
wc -c /tmp/shell-sent.html
grep -o '<script[^>]*>' /tmp/shell-sent.html
sed -n '/<script/,/<\/script>/p' /tmp/shell-sent.html | head -30
echo "== curl -L chain for /wiki/feedback?sent=1 =="
curl -sL -o /tmp/chain-final.html -w 'final: %{http_code} %{url_effective} redirects: %{num_redirects}\n' "$P/wiki/feedback?sent=1"
grep -c 'Thank you!' /tmp/chain-final.html || true
grep -o '<title>[^<]*</title>' /tmp/chain-final.html
