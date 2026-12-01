#!/bin/bash
# Runs ON the hub: carry binary + deploy script to awsbox, run the deploy.
set -eu
cd ~/phext-lattice-reader
scp -q -o StrictHostKeyChecking=accept-new target/release/phext-edit wbic16@100.78.221.38:/home/wbic16/phext-edit.sso-signin
scp -q -o StrictHostKeyChecking=accept-new /home/wbic16/wiki-sso-awsbox-deploy.sh wbic16@100.78.221.38:/home/wbic16/wiki-sso-awsbox-deploy.sh
ssh -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 bash /home/wbic16/wiki-sso-awsbox-deploy.sh
