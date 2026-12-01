#!/bin/bash
# Runs ON the hub: carry the byte-compare to awsbox and run it there.
set -eu
scp -q -o StrictHostKeyChecking=accept-new /home/wbic16/wiki-sso-awsbox-verify-secret.sh wbic16@100.78.221.38:/home/wbic16/wiki-sso-awsbox-verify-secret.sh
ssh -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 bash /home/wbic16/wiki-sso-awsbox-verify-secret.sh
