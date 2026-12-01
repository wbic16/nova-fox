#!/bin/bash
# Runs ON the hub: stage the EE 1537 payload to awsbox, run the swap, push the app branch.
set -eu
A=wbic16@100.78.221.38
scp -o BatchMode=yes -o ConnectTimeout=20 ~/wiki-repair-app/target/release/phext-edit $A:/home/wbic16/nova-fox-wiki/bin/phext-edit.new-ee1537
scp -o BatchMode=yes -o ConnectTimeout=20 ~/wiki-merged-ee1537.phext $A:/home/wbic16/nova-fox-wiki/data/wiki.phext.new-ee1537
scp -o BatchMode=yes -o ConnectTimeout=20 ~/feedback-merged-ee1537.phext $A:/home/wbic16/nova-fox-wiki/data/feedback.phext.new-ee1537
scp -o BatchMode=yes -o ConnectTimeout=20 ~/wikibox-repo/nova-fox/build-wiki.py $A:/home/wbic16/nova-fox-wiki/src/build-wiki.py.new-ee1537
scp -o BatchMode=yes -o ConnectTimeout=20 ~/awsbox-deploy-ee1537.sh $A:/home/wbic16/awsbox-deploy-ee1537.sh
ssh -o BatchMode=yes -o ConnectTimeout=20 $A "bash ~/awsbox-deploy-ee1537.sh"
echo "== push app branch =="
cd ~/wiki-repair-app
git push origin emise/wiki-repair-ee1537 2>&1 | tail -3
git ls-remote origin emise/wiki-repair-ee1537
