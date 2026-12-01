#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/build-ee1736-longears
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" "hub-edit-world.py" "wbic16@100.88.154.1:/tmp/hub-edit-world-1736.py" || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core python3 "/tmp/hub-edit-world-1736.py" > "edit-world.out" 2>&1; echo "exit=$?"; cat "edit-world.out"
