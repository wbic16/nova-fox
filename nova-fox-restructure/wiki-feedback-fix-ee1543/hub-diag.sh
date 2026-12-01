#!/bin/bash
# Diagnosis EE 1543 — Nova Wiki feedback, player path, PUBLIC surface, signed-out.
# Runs ON the hub. Read-only except one signed-out POST (refused by design today).
set -u
P=https://fox.phext.io
D=~/wiki-feedback-diag-ee1543
mkdir -p $D

echo "===== 1. Feedback page as a signed-out player gets it (coordinate URL) ====="
curl -s -i "$P/wiki/?c=1.1.1/1.1.3/1.1.1" -o $D/page-coord.txt
head -1 $D/page-coord.txt
echo "--- form block ---"
grep -o '<form[^>]*>' $D/page-coord.txt
grep -o '<input[^>]*>' $D/page-coord.txt | head
grep -o '<textarea[^>]*>' $D/page-coord.txt | head
grep -o '<button[^>]*>[^<]*</button>' $D/page-coord.txt | head
echo "--- sign-in step text near the form ---"
grep -o 'sign in[^<]*' $D/page-coord.txt | head -3

echo "===== 2. The in-game door ====="
curl -s -o /dev/null -w 'door: %{http_code} -> %{redirect_url}\n' "$P/wiki/feedback?from=game&ee=1543"
curl -s "$P/wiki/?from=game&ee=1543" -o $D/door-landing.html
echo "door landing bytes: $(wc -c < $D/door-landing.html)"
echo "router present: $(grep -c 'location.replace' $D/door-landing.html)"
echo "feedback mapping: $(grep -c '1.1.1/1.1.3/1.1.1' $D/door-landing.html)"

echo "===== 3. Signed-out POST, exactly what a browser sends ====="
curl -s -i -X POST "$P/wiki/feedback/submit" \
  -H 'Content-Type: application/x-www-form-urlencoded' \
  -H 'Accept: text/html,application/xhtml+xml' \
  --data 'name=DiagProbe&note=diagnosis+probe+EE1543' -o $D/post-signedout.txt
cat $D/post-signedout.txt

echo "===== 4. Session state, signed out ====="
curl -s "$P/api/session"; echo
curl -s "$P/api/wiki/status"; echo

echo "===== 5. Feedback page via loopback slug (app's own route, for contrast) ====="
ssh -o BatchMode=yes -o ConnectTimeout=20 wbic16@100.78.221.38 \
  "curl -s http://127.0.0.1:8082/wiki/feedback | grep -o '<form[^>]*>'; curl -s -o /dev/null -w 'loopback POST signed-out: %{http_code}\n' -X POST -d 'name=T&note=x' http://127.0.0.1:8082/wiki/feedback/submit; sha256sum ~/nova-fox-wiki/data/feedback.phext"
echo "DONE"
