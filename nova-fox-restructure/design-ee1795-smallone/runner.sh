#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/design-ee1795-smallone
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
for i in 1 2 3 4; do
  scp "${SSH_OPTS[@]}" "hub-investigate$i.sh" "wbic16@100.88.154.1:/tmp/hub-inv$i-ee1795.sh" || exit 1
done
for i in 1 2 3 4; do
  ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash "/tmp/hub-inv$i-ee1795.sh" > "out-0$i.txt" 2>&1; echo "inv$i exit=$?"
done
wc -l out-*.txt
