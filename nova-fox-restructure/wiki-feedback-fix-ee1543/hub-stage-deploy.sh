#!/bin/bash
# Runs ON the hub: stage the EE 1543 payload to awsbox and run the swap.
set -eu
A=wbic16@100.78.221.38
scp -o BatchMode=yes -o ConnectTimeout=20 ~/wiki-repair-app/target/release/phext-edit $A:/home/wbic16/nova-fox-wiki/bin/phext-edit.new-ee1543
scp -o BatchMode=yes -o ConnectTimeout=20 ~/wiki-merged-ee1543.phext $A:/home/wbic16/nova-fox-wiki/data/wiki.phext.new-ee1543
scp -o BatchMode=yes -o ConnectTimeout=20 ~/feedback-merged-ee1543.phext $A:/home/wbic16/nova-fox-wiki/data/feedback.phext.new-ee1543
scp -o BatchMode=yes -o ConnectTimeout=20 ~/wikibox-repo/nova-fox/build-wiki.py $A:/home/wbic16/nova-fox-wiki/src/build-wiki.py.new-ee1543
scp -o BatchMode=yes -o ConnectTimeout=20 ~/awsbox-deploy-ee1543.sh $A:/home/wbic16/awsbox-deploy-ee1543.sh
ssh -o BatchMode=yes -o ConnectTimeout=20 $A "bash ~/awsbox-deploy-ee1543.sh"
