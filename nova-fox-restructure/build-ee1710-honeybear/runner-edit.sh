#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/build-ee1710-honeybear
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" "hub-edit-world.py" "wbic16@100.88.154.1:/tmp/hub-edit-world-1710.py" || exit 1
scp "${SSH_OPTS[@]}" "hub-edit-game.py" "wbic16@100.88.154.1:/tmp/hub-edit-game-1710.py" || exit 1
scp "${SSH_OPTS[@]}" "hub-edit-test.py" "wbic16@100.88.154.1:/tmp/hub-edit-test-1710.py" || exit 1
scp "${SSH_OPTS[@]}" "hub-edit.sh" "wbic16@100.88.154.1:/tmp/hub-edit-1710.sh" || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash "/tmp/hub-edit-1710.sh" > "edit.out" 2>&1; echo "exit=$?"; cat "edit.out"
