#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/consumer-ee1477-crosshome
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-commit.sh wbic16@100.88.154.1:/tmp/hub-commit-1477.sh || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-commit-1477.sh" > commit.out 2>&1; echo "exit=$?"; cat commit.out
