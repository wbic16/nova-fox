#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/design-ee1417-crosshome
chmod +x hub-ground.sh
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-ground.sh wbic16@100.88.154.1:/tmp/hub-ground1417.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-ground1417.sh > ground.out 2>&1; echo "exit=$?"; wc -l ground.out; cat ground.out
