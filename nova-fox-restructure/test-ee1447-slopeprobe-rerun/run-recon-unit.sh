#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/test-ee1447-slopeprobe-rerun
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-recon-unit.sh wbic16@100.88.154.1:/tmp/hub-recon-unit1447.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-recon-unit1447.sh > recon-unit.out 2>&1; echo "exit=$?"; cat recon-unit.out
