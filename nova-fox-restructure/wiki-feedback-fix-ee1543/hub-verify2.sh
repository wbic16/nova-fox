#!/bin/bash
# Verification 2 EE 1543 — the full player path, emulating the browser's
# fragment-router hop in bash. Runs ON the hub, public surface.
set -u
P=https://fox.phext.io
D=~/wiki-feedback-verify2-ee1543
mkdir -p $D
pass=0; fail=0
chk() { if [ "$2" = "$3" ]; then echo "PASS: $1"; pass=$((pass+1)); else echo "FAIL: $1 (want [$2] got [$3])"; fail=$((fail+1)); fi }

# The router target for the feedback coordinate, read from the live shell.
target_of() {
  curl -s "$P/wiki/?x=1" | grep -o '"1.1.1/1.1.3/1.1.1":"[^"]*"' | head -1 | sed 's/.*":"//; s/"$//'
}

echo "== the in-game door, followed the way a browser follows it =="
curl -s -o /dev/null -w 'door: %{http_code} -> %{redirect_url}\n' "$P/wiki/feedback?from=game&ee=1543"
T=$(target_of)
echo "router target for the feedback coord: $T"
chk "router target is the coordinate address (no door loop)" "/wiki/?c=1.1.1/1.1.3/1.1.1" "$T"
curl -s "$P$T&from=game&ee=1543" -o $D/door-final.html
chk "door final hop 200" 200 "$(curl -s -o /dev/null -w '%{http_code}' "$P$T&from=game&ee=1543")"
chk "door lands on the Feedback page" 1 "$(grep -c '<h1>Feedback</h1>' $D/door-final.html)"
chk "door landing carries the form" 1 "$(grep -c 'action=\"/wiki/feedback/submit\"' $D/door-final.html)"

echo "== submission 3: the whole chain, hop by hop =="
loc=$(curl -s -o /dev/null -w '%{redirect_url}' -X POST "$P/wiki/feedback/submit" \
  --data-urlencode "fox_name=Penelope Test Fox" \
  --data-urlencode "note=EE1543 verification note three - the full chain lands. Please delete.")
echo "submit redirect: $loc"
chk "submit redirects to the door address" "https://fox.phext.io/wiki/feedback?sent=1" "$loc"
curl -s -o /dev/null -w 'door hop: %{http_code} -> %{redirect_url}\n' "$P/wiki/feedback?sent=1"
T=$(target_of)
curl -s "$P$T&sent=1" -o $D/submit-final.html
chk "submit final hop 200" 200 "$(curl -s -o /dev/null -w '%{http_code}' "$P$T&sent=1")"
chk "thank-you state shows" 1 "$(grep -c 'Thank you!' $D/submit-final.html)"
chk "final hop is the Feedback page" 1 "$(grep -c '<h1>Feedback</h1>' $D/submit-final.html)"

echo "== the friendly not-sent landing =="
curl -s "$P/wiki/?c=1.1.1/1.1.3/1.1.1&notice=empty" -o $D/notice.html
chk "notice=empty renders kindly" 1 "$(grep -c 'nothing was sent' $D/notice.html)"
loc=$(curl -s -o /dev/null -w '%{redirect_url}' -X POST "$P/wiki/feedback/submit" --data-urlencode "fox_name=NoNote" --data-urlencode "note=")
chk "empty note redirects to notice=empty" "https://fox.phext.io/wiki/feedback?notice=empty" "$loc"

echo "== read-back =="
ssh -o BatchMode=yes -o ConnectTimeout=20 wbic16@100.78.221.38 "grep -a -c 'EE1543 verification note' ~/nova-fox-wiki/data/feedback.phext; grep -a -c 'PENDING' ~/nova-fox-wiki/data/feedback.phext"
echo "RESULT: pass=$pass fail=$fail"
