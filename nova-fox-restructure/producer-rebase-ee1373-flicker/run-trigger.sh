#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/producer-rebase-ee1373-flicker
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-trigger.sh wbic16@100.88.154.1:/tmp/hub-trigger1373.sh || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-trigger1373.sh" > trigger.out 2>&1; echo "exit=$?"; cat trigger.out
