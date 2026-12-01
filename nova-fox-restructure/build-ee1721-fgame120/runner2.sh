#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/build-ee1721-fgame120
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
for f in hub-edit.py hub-edit.sh; do scp "${SSH_OPTS[@]}" "$f" "wbic16@100.88.154.1:/tmp/$f" || exit 1; done
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash "/tmp/hub-edit.sh" > "edit.out" 2>&1; echo "exit=$?"; cat "edit.out"
