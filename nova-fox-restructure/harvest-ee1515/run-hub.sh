#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/harvest-ee1515
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
for s in hub-check hub-extra hub-jenkins3; do
  scp "${SSH_OPTS[@]}" $s.sh wbic16@100.88.154.1:/tmp/$s-ee1515.sh || exit 1
done
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-check-ee1515.sh > hub-check.txt 2>&1; echo "hub-check exit=$?"
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-extra-ee1515.sh > hub-extra.txt 2>&1; echo "extra exit=$?"
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-jenkins3-ee1515.sh > jenkins-final.txt 2>&1; echo "jenkins exit=$?"
cat hub-check.txt; echo ===EXTRA===; cat hub-extra.txt; echo ===JENKINS===; cat jenkins-final.txt
