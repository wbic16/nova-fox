#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/consumer-ee1388
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-land.sh wbic16@100.88.154.1:/tmp/hub-land1388.sh || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-land1388.sh" > land.out 2>&1; echo "exit=$?"; cat land.out
