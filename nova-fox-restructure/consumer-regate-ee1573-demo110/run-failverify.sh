#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/consumer-regate-ee1573-demo110
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-failverify.sh wbic16@100.88.154.1:/tmp/hub-failverify-ee1573.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-failverify-ee1573.sh > verify.out 2>&1; echo "exit=$?"; cat verify.out
