#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/diagnosis-ee1566-consumer115
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-diag2.sh wbic16@100.88.154.1:/tmp/hub-diag2-ee1566.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-diag2-ee1566.sh > diag2.out 2>&1; echo "exit=$?"; cat diag2.out
