#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/consumer-withe-ship
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-stage.sh wbic16@100.88.154.1:/tmp/hub-stage-withe.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-stage-withe.sh > stage.out 2>&1; echo "exit=$?"; cat stage.out
