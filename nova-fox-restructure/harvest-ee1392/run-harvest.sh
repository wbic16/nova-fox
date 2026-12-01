#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/harvest-ee1392
chmod +x hub-harvest.sh
# scp the script over using the established direct-to-hub recipe (run-close.sh pattern)
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-harvest.sh wbic16@100.88.154.1:/tmp/hub-harvest1392.sh || exit 1
# invoke by bare path via fleet-ssh.sh (task instruction)
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-harvest1392.sh > recon.out 2>&1; echo "exit=$?"; cat recon.out
