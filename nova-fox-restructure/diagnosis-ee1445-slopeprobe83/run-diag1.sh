#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/diagnosis-ee1445-slopeprobe83
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-diag1.sh wbic16@100.88.154.1:/tmp/hub-diag1445-1.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-diag1445-1.sh > hub-diag1.out 2>&1; echo "exit=$?"; wc -l hub-diag1.out; head -n 20 hub-diag1.out
