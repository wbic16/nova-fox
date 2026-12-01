#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/design-ee1516-monster
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
for s in hub-recon hub-recon2; do
  scp "${SSH_OPTS[@]}" $s.sh wbic16@100.88.154.1:/tmp/$s-ee1516.sh || exit 1
  ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/$s-ee1516.sh > ${s#hub-}.tmp 2>&1; echo "$s exit=$?"
done
mv recon.tmp recon.out; mv recon2.tmp recon2.out
wc -l recon.out recon2.out; head -n 100 recon.out
