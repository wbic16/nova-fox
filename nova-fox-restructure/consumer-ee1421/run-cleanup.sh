#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/consumer-ee1421
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-cleanup.sh wbic16@100.88.154.1:/tmp/hub-cleanup1421.sh || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-cleanup1421.sh" > cleanup.out 2>&1; echo "exit=$?"; cat cleanup.out
