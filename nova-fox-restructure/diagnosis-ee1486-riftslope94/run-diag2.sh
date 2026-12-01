#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/diagnosis-ee1486-riftslope94
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-diag2.sh wbic16@100.88.154.1:/tmp/hub-diag1486-2.sh || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-diag1486-2.sh" > diag2.out 2>&1; echo "exit=$?"; wc -l diag2.out; cat diag2.out
