#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/diagnosis-ee1575-j117-consoleclose
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-diag6.sh wbic16@100.88.154.1:/tmp/hub-diag6-ee1575.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-diag6-ee1575.sh > diag6.out 2>&1; echo "exit=$?"; cat diag6.out
