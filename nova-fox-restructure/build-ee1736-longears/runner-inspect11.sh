#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/build-ee1736-longears
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" "hub-inspect11.sh" "wbic16@100.88.154.1:/tmp/hub-inspect11-1736.sh" || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash "/tmp/hub-inspect11-1736.sh" > "inspect11.out" 2>&1; echo "exit=$?"; cat "inspect11.out"
