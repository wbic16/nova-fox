#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/harvest-ee1506
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-check.sh wbic16@100.88.154.1:/tmp/hub-check-ee1506.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-check-ee1506.sh > hub-check.txt 2>&1; echo "hub-check exit=$?"
scp "${SSH_OPTS[@]}" hub-jenkins3.sh wbic16@100.88.154.1:/tmp/hub-jenkins3-ee1506.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-jenkins3-ee1506.sh > jenkins-final.txt 2>&1; echo "jenkins exit=$?"
scp "${SSH_OPTS[@]}" hub-extra.sh wbic16@100.88.154.1:/tmp/hub-extra-ee1506.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-extra-ee1506.sh > hub-extra.txt 2>&1; echo "extra exit=$?"
cat hub-check.txt; echo ===JENKINS===; cat jenkins-final.txt; echo ===EXTRA===; cat hub-extra.txt
