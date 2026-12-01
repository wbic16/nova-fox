#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-consumer6-trigger.sh wbic16@100.88.154.1:/tmp/hub-consumer6-trigger.sh || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-consumer6-trigger.sh" > hub-consumer6-trigger.out 2>&1; echo "exit=$?"; cat hub-consumer6-trigger.out
