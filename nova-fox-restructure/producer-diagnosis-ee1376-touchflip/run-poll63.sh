#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/producer-diagnosis-ee1376-touchflip
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-poll63.sh wbic16@100.88.154.1:/tmp/hub-poll1376-63.sh || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-poll1376-63.sh" > poll63.out 2>&1; echo "exit=$?"; cat poll63.out
