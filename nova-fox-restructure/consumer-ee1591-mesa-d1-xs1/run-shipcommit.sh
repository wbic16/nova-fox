#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/consumer-ee1591-mesa-d1-xs1
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-shipcommit.sh wbic16@100.88.154.1:/tmp/hub-shipcommit-ee1591.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-shipcommit-ee1591.sh > shipcommit.out 2>&1; echo "exit=$?"; cat shipcommit.out
