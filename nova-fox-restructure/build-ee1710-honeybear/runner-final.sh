#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/build-ee1710-honeybear
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" "hub-final.sh" "wbic16@100.88.154.1:/tmp/hub-final-1710.sh" || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash "/tmp/hub-final-1710.sh" > "final.out" 2>&1; echo "exit=$?"; cat "final.out"
