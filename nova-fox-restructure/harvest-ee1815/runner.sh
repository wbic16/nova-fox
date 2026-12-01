#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/harvest-ee1815
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" "hub-check.sh" "wbic16@100.88.154.1:/tmp/hub-check-harvest-ee1815.sh" || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash "/tmp/hub-check-harvest-ee1815.sh" > "hub.out" 2>&1; echo "exit=$?"; cat "hub.out"
