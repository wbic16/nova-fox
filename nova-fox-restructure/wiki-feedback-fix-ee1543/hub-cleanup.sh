#!/bin/bash
# Runs ON the hub: stop the wiki, clean the test notes out of the
# feedback book, restart, verify.
set -eu
A=wbic16@100.78.221.38
ssh -o BatchMode=yes -o ConnectTimeout=20 $A "systemctl --user stop nova-fox-wiki.service"
scp -o BatchMode=yes -o ConnectTimeout=20 $A:/home/wbic16/nova-fox-wiki/data/feedback.phext ~/feedback-cleanup-ee1543.phext
python3 ~/hub-cleanup.py
scp -o BatchMode=yes -o ConnectTimeout=20 ~/feedback-cleaned-ee1543.phext $A:/home/wbic16/nova-fox-wiki/data/feedback.phext.new-clean
ssh -o BatchMode=yes -o ConnectTimeout=20 $A "cd ~/nova-fox-wiki && cp -a data/feedback.phext data/feedback.phext.bak-ee1543-notes && mv data/feedback.phext.new-clean data/feedback.phext && chmod 600 data/feedback.phext && systemctl --user start nova-fox-wiki.service && sleep 2 && systemctl --user is-active nova-fox-wiki.service && sha256sum data/feedback.phext && grep -a -c 'EE1543 verification note' data/feedback.phext || echo 'test notes gone (grep found 0)'"
echo "== public surface still healthy =="
curl -s https://fox.phext.io/api/wiki/status; echo
curl -s -o /dev/null -w 'feedback page: %{http_code}\n' "https://fox.phext.io/wiki/?c=1.1.1/1.1.3/1.1.1"
