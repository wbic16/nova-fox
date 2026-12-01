#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/test-ee1399-harness24fix
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-console-detail.sh wbic16@100.88.154.1:/tmp/hub-console-detail1399.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-console-detail1399.sh > console-detail.out 2>&1; echo "exit=$?"; cat console-detail.out
