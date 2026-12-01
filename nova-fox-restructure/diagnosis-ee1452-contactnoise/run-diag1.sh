#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/diagnosis-ee1452-contactnoise
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-diag1.sh wbic16@100.88.154.1:/tmp/hub-diag1452-1.sh || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-diag1452-1.sh" > diag1.out 2>&1; echo "exit=$?"; wc -l diag1.out; head -c 2000 diag1.out
