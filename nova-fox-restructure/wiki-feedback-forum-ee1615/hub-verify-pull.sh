#!/bin/bash
# Runs ON the hub: verification step 4 (pull proof) for EE 1616.
set -eu
P=https://fox.phext.io
D=~/wiki-feedback-verify-ee1616
A=wbic16@100.78.221.38
COORD=$(cat $D/test-coord.txt)
echo "pull proof on test scroll $COORD"
swap_book() { # $1 = hub-side file to install as the live feedback book
  ssh -o BatchMode=yes -o ConnectTimeout=20 $A "systemctl --user stop nova-fox-wiki.service"
  scp -o BatchMode=yes -o ConnectTimeout=20 "$1" $A:/home/wbic16/nova-fox-wiki/data/feedback.phext.new-pull
  ssh -o BatchMode=yes -o ConnectTimeout=20 $A "cd ~/nova-fox-wiki && mv data/feedback.phext.new-pull data/feedback.phext && chmod 600 data/feedback.phext && systemctl --user start nova-fox-wiki.service && sleep 2 && systemctl --user is-active nova-fox-wiki.service && sha256sum data/feedback.phext"
}
scp -o BatchMode=yes -o ConnectTimeout=20 $A:/home/wbic16/nova-fox-wiki/data/feedback.phext $D/book-pull-in.phext
python3 ~/hub-pull-flip.py $D/book-pull-in.phext $D/book-pulled.phext "$COORD" PUBLIC PULLED
swap_book $D/book-pulled.phext
curl -s "$P/wiki/?c=1.1.1/1.1.3/1.1.1" -o $D/page-pulled.html
if grep -q -F "EE1616 forum verification post" $D/page-pulled.html; then echo "FAIL: pulled post still listed"; exit 1; else echo "PASS: pulled post absent from list"; fi
python3 ~/hub-pull-flip.py $D/book-pulled.phext $D/book-restored.phext "$COORD" PULLED PUBLIC
swap_book $D/book-restored.phext
curl -s "$P/wiki/?c=1.1.1/1.1.3/1.1.1" -o $D/page-restored.html
if grep -q -F "EE1616 forum verification post" $D/page-restored.html; then echo "PASS: post present again after flip back"; else echo "FAIL: post missing after flip back"; exit 1; fi
grep -q -F "— Forum Test Fox · ▲ 1" $D/page-restored.html && echo "PASS: vote count (1) survived the pull flip" || { echo "FAIL: vote count lost"; exit 1; }
echo "STEP 4 DONE"
