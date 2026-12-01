#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/consumer-regate-ee1573-demo110
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-console117.sh wbic16@100.88.154.1:/tmp/hub-console117-ee1573.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-console117-ee1573.sh > console117.out 2>&1; echo "exit=$?"; cat console117.out
