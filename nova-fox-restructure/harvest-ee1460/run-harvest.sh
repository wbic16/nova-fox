#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/harvest-ee1460
chmod +x hub-harvest.sh hub-trees.sh
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-harvest.sh wbic16@100.88.154.1:/tmp/hub-harvest1460.sh || exit 1
scp "${SSH_OPTS[@]}" hub-trees.sh wbic16@100.88.154.1:/tmp/hub-trees1460.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-harvest1460.sh > recon.out 2>&1; echo "recon_exit=$?"
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-trees1460.sh > trees.out 2>&1; echo "trees_exit=$?"
cat recon.out; echo "=====TREES====="; cat trees.out
