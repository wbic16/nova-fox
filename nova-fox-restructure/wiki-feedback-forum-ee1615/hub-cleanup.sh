#!/bin/bash
# Runs ON the hub: stop the wiki, clean the test scroll out of the
# feedback book, restart, verify. EE 1616.
set -eu
A=wbic16@100.78.221.38
D=~/wiki-feedback-verify-ee1616
ssh -o BatchMode=yes -o ConnectTimeout=20 $A "systemctl --user stop nova-fox-wiki.service"
scp -o BatchMode=yes -o ConnectTimeout=20 $A:/home/wbic16/nova-fox-wiki/data/feedback.phext $D/book-cleanup-in.phext
python3 ~/hub-cleanup-ee1616.py
scp -o BatchMode=yes -o ConnectTimeout=20 $D/book-cleaned.phext $A:/home/wbic16/nova-fox-wiki/data/feedback.phext.new-clean
ssh -o BatchMode=yes -o ConnectTimeout=20 $A "cd ~/nova-fox-wiki && cp -a data/feedback.phext data/feedback.phext.bak-ee1616-tests && mv data/feedback.phext.new-clean data/feedback.phext && chmod 600 data/feedback.phext && systemctl --user start nova-fox-wiki.service && sleep 2 && systemctl --user is-active nova-fox-wiki.service && sha256sum data/feedback.phext && wc -c data/feedback.phext"
echo "== public surface after cleanup =="
curl -s https://fox.phext.io/wiki/?c=1.1.1/1.1.3/1.1.1 -o $D/page-final.html
grep -q -F "What players are saying" $D/page-final.html && echo "PASS: list section present after cleanup"
grep -q -F "No notes yet" $D/page-final.html && echo "PASS: empty-list line back (no public posts)"
if grep -q -F "EE1616 forum verification post" $D/page-final.html; then echo "FAIL: test post still public"; exit 1; else echo "PASS: no test content on the page"; fi
ssh -o BatchMode=yes -o ConnectTimeout=20 $A "grep -a -c 'EE1616 forum verification' ~/nova-fox-wiki/data/feedback.phext || echo 'PASS: no test content in the book (grep 0)'"
echo "STEP 5 DONE"
