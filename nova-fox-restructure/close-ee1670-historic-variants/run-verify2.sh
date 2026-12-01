#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/close-ee1670-historic-variants
chmod +x hub-verify2.sh
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-verify2.sh wbic16@100.88.154.1:/tmp/hub-close-ee1670-2.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-close-ee1670-2.sh > verify2.out 2>&1; echo "exit=$?"; cat verify2.out
