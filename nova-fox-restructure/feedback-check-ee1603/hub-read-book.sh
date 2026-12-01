#!/bin/bash
# Runs ON the hub: stat + fetch the live feedback book from awsbox, dump it.
set -u
D=~/feedback-check-ee1603
mkdir -p $D
A=wbic16@100.78.221.38
echo "== awsbox book stat =="
ssh -o BatchMode=yes -o ConnectTimeout=20 $A "ls -l --time-style=full-iso ~/nova-fox-wiki/data/feedback.phext; sha256sum ~/nova-fox-wiki/data/feedback.phext; systemctl --user is-active nova-fox-wiki.service"
scp -o BatchMode=yes -o ConnectTimeout=20 $A:/home/wbic16/nova-fox-wiki/data/feedback.phext $D/feedback-live.phext
echo "== dump =="
python3 ~/dump_book.py $D/feedback-live.phext
