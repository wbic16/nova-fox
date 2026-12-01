#!/bin/bash
# Verification EE 1543 — public played path, signed out. Runs ON the hub.
set -u
P=https://fox.phext.io
D=~/wiki-feedback-verify-ee1543
mkdir -p $D
pass=0; fail=0
chk() { if [ "$2" = "$3" ]; then echo "PASS: $1"; pass=$((pass+1)); else echo "FAIL: $1 (want [$2] got [$3])"; fail=$((fail+1)); fi }

echo "== the Feedback page a player sees =="
curl -s "$P/wiki/?c=1.1.1/1.1.3/1.1.1" -o $D/page.html
chk "page 200" 200 "$(curl -s -o /dev/null -w '%{http_code}' "$P/wiki/?c=1.1.1/1.1.3/1.1.1")"
chk "form present" 1 "$(grep -c 'action=\"/wiki/feedback/submit\"' $D/page.html)"
chk "new copy: no sign-in needed" 1 "$(grep -c 'no sign-in needed' $D/page.html)"
chk "new copy: never posted" 1 "$(grep -c 'never posted on the wiki' $D/page.html)"
chk "trap field present" 1 "$(grep -c 'name=\"website\"' $D/page.html)"
chk "old copy gone (sign in first)" 0 "$(grep -c 'sign in first' $D/page.html)"
chk "door still 302" 302 "$(curl -s -o /dev/null -w '%{http_code}' "$P/wiki/feedback?from=game&ee=1543")"

echo "== submission 1 (unsigned, browser-style) =="
code1=$(curl -s -o $D/post1.txt -w '%{http_code}' -X POST "$P/wiki/feedback/submit" \
  --data-urlencode "fox_name=Penelope Test Fox" \
  --data-urlencode "note=EE1543 verification note one - the unsigned lane lands. Please delete.")
echo "post1 body: $(cat $D/post1.txt)"
chk "post1 is 302" 302 "$code1"
curl -s "$P/wiki/feedback?sent=1" -o $D/landing1.html
chk "thank-you shows after post1" 1 "$(grep -c 'Thank you!' $D/landing1.html)"

echo "== submission 2 (unsigned, different note) =="
code2=$(curl -s -o /dev/null -w '%{http_code}' -X POST "$P/wiki/feedback/submit" \
  --data-urlencode "fox_name=Penelope Test Fox" \
  --data-urlencode "note=EE1543 verification note two - a second unsigned note also lands. Please delete.")
chk "post2 is 302" 302 "$code2"

echo "== trap field writes nothing (public) =="
ssh -o BatchMode=yes -o ConnectTimeout=20 wbic16@100.78.221.38 "sha256sum ~/nova-fox-wiki/data/feedback.phext" > $D/fb-before-trap.txt
curl -s -o /dev/null -X POST "$P/wiki/feedback/submit" \
  --data-urlencode "fox_name=Bot" --data-urlencode "note=spammy" --data-urlencode "website=http://example.invalid"
ssh -o BatchMode=yes -o ConnectTimeout=20 wbic16@100.78.221.38 "sha256sum ~/nova-fox-wiki/data/feedback.phext" > $D/fb-after-trap.txt
chk "book unchanged by trap submission" "$(cut -d' ' -f1 $D/fb-before-trap.txt)" "$(cut -d' ' -f1 $D/fb-after-trap.txt)"

echo "== read-back: the notes in the book Will reads =="
ssh -o BatchMode=yes -o ConnectTimeout=20 wbic16@100.78.221.38 "grep -a -c 'EE1543 verification note' ~/nova-fox-wiki/data/feedback.phext; grep -a -c 'PENDING' ~/nova-fox-wiki/data/feedback.phext; sha256sum ~/nova-fox-wiki/data/feedback.phext"
echo "RESULT: pass=$pass fail=$fail"
