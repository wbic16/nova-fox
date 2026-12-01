#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/harvest-ee1496
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-check.sh wbic16@100.88.154.1:/tmp/hub-check-ee1496.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-check-ee1496.sh > hub-check.txt 2>&1; echo "exit=$?"; cat hub-check.txt
scp "${SSH_OPTS[@]}" hub-jenkins3.sh wbic16@100.88.154.1:/tmp/hub-jenkins3-ee1496.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-jenkins3-ee1496.sh > jenkins-final.txt 2>&1; echo "exit=$?"; cat jenkins-final.txt
