#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/consumer-ee1511-bloom
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-waitunit.sh wbic16@100.88.154.1:/tmp/hub-waitunit-bloom1511.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-waitunit-bloom1511.sh >> build.out 2>&1; echo "exit=$?"; tail -12 build.out
