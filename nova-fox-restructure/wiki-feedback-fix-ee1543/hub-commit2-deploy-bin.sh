#!/bin/bash
# Runs ON the hub: commit the router fix, push, deploy binary-only to awsbox.
set -eu
cd ~/wiki-repair-app
git add src/bin/phext_edit.rs
git commit -m "Wiki fragment router (EE 1543): the Feedback page's fragment target is its coordinate address, not the door-owned slug (shell/door loop in a real browser); query join merges into targets that already carry a query"
git push origin emise/wiki-repair-ee1537
git ls-remote origin emise/wiki-repair-ee1537
A=wbic16@100.78.221.38
scp -o BatchMode=yes -o ConnectTimeout=20 ~/wiki-repair-app/target/release/phext-edit $A:/home/wbic16/nova-fox-wiki/bin/phext-edit.new-ee1543b
scp -o BatchMode=yes -o ConnectTimeout=20 ~/awsbox-deploy-bin-ee1543.sh $A:/home/wbic16/awsbox-deploy-bin-ee1543.sh
ssh -o BatchMode=yes -o ConnectTimeout=20 $A "bash ~/awsbox-deploy-bin-ee1543.sh"
