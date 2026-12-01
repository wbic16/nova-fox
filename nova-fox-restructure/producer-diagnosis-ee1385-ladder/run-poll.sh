#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/producer-diagnosis-ee1385-ladder
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-poll.sh wbic16@100.88.154.1:/tmp/hub-poll1385.sh || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-poll1385.sh" > poll.out 2>&1; echo "exit=$?"; cat poll.out
