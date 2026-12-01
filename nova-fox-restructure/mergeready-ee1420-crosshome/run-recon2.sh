#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/mergeready-ee1420-crosshome
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-recon2.sh wbic16@100.88.154.1:/tmp/hub-recon1420b.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-recon1420b.sh > recon2.out 2>&1; echo "exit=$?"; cat recon2.out
