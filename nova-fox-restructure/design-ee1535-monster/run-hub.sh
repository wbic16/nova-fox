#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/design-ee1535-monster
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
for s in hub-recon hub-recon2 hub-recon3 hub-recon4; do
  scp "${SSH_OPTS[@]}" $s.sh wbic16@100.88.154.1:/tmp/$s-ee1535.sh || exit 1
  ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/$s-ee1535.sh > $s.tmp 2>&1; echo "$s exit=$?"
  mv $s.tmp $s.out
done
wc -l hub-recon.out hub-recon2.out hub-recon3.out hub-recon4.out; grep -h "^EE" hub-recon.out
