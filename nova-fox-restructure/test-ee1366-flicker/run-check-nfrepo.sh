#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/test-ee1366-flicker
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-check-nfrepo.sh wbic16@100.88.154.1:/tmp/hub-check1366.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-check1366.sh > check-nfrepo.out 2>&1; echo "exit=$?"; cat check-nfrepo.out
