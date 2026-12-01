#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/producer-diagnosis-ee1376-touchflip
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-trigger73.sh wbic16@100.88.154.1:/tmp/hub-trig1376-73.sh || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-trig1376-73.sh" > trigger73.out 2>&1; echo "exit=$?"; cat trigger73.out
