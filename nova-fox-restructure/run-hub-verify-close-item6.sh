#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-verify-close-item6.sh wbic16@100.88.154.1:/tmp/hub-verify-close-item6.sh || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-verify-close-item6.sh" > hub-verify-close-item6.out 2>&1; echo "exit=$?"; cat hub-verify-close-item6.out
