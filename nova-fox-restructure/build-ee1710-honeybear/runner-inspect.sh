#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/build-ee1710-honeybear
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
for f in hub-inspect.sh hub-inspect2.sh; do scp "${SSH_OPTS[@]}" "$f" "wbic16@100.88.154.1:/tmp/$f" || exit 1; done
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash "/tmp/hub-inspect.sh" > "inspect.out" 2>&1; echo "i1 exit=$?"; cat "inspect.out"
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash "/tmp/hub-inspect2.sh" > "inspect2.out" 2>&1; echo "i2 exit=$?"; cat "inspect2.out"
