#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/build-ee1710-honeybear
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
for f in hub-create.sh hub-inspect11.sh; do scp "${SSH_OPTS[@]}" "$f" "wbic16@100.88.154.1:/tmp/$f" || exit 1; done
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash "/tmp/hub-inspect11.sh" > "inspect11.out" 2>&1; echo "i11 exit=$?"; cat "inspect11.out"
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash "/tmp/hub-create.sh" > "create.out" 2>&1; echo "create exit=$?"; cat "create.out"
