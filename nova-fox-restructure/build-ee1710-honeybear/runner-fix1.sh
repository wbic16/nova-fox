#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/build-ee1710-honeybear
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" "hub-fix1.py" "wbic16@100.88.154.1:/tmp/hub-fix1-1710.py" || exit 1
scp "${SSH_OPTS[@]}" "hub-fix1.sh" "wbic16@100.88.154.1:/tmp/hub-fix1-1710.sh" || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash "/tmp/hub-fix1-1710.sh" > "fix1.out" 2>&1; echo "exit=$?"; cat "fix1.out"
